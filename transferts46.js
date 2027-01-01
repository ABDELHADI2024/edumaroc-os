"use strict";

/**
 * V4.6 transfer domain rules.
 * Pure domain module: no database access and no authorization claim.
 * Server-side authorization + transactional persistence are required in production.
 */
const STATES = Object.freeze([
  "draft", "submitted", "destination_review", "destination_accepted",
  "destination_rejected", "source_review", "blocked", "ready",
  "completed", "cancelled", "expired"
]);

const TRANSITIONS = Object.freeze({
  draft: ["submitted", "cancelled"],
  submitted: ["destination_review", "cancelled", "expired"],
  destination_review: ["destination_accepted", "destination_rejected", "cancelled", "expired"],
  destination_accepted: ["source_review", "cancelled", "expired"],
  destination_rejected: [],
  source_review: ["blocked", "ready", "cancelled", "expired"],
  blocked: ["source_review", "cancelled", "expired"],
  ready: ["completed", "cancelled", "expired"],
  completed: [],
  cancelled: [],
  expired: []
});

const ROLES = Object.freeze({
  source: ["school_admin", "school_director"],
  destination: ["school_admin", "school_director"],
  guardian: ["guardian"],
  student: ["student"]
});

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

function validateDraft(input) {
  assert(input && typeof input === "object", "Données de transfert manquantes.");
  for (const field of ["studentIdentityId", "sourceSiteId", "destinationSiteId", "reasonCode"]) {
    assert(input[field] !== undefined && input[field] !== null && String(input[field]).trim(), "Champ obligatoire : " + field);
  }
  assert(String(input.sourceSiteId) !== String(input.destinationSiteId), "La destination doit être différente de l'origine.");
  if (input.requestedEffectiveDate) {
    assert(/^\d{4}-\d{2}-\d{2}$/.test(input.requestedEffectiveDate), "Date d'effet invalide.");
    const d = new Date(input.requestedEffectiveDate + "T00:00:00Z");
    assert(!Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === input.requestedEffectiveDate, "Date d'effet invalide.");
  }
  return {
    studentIdentityId: String(input.studentIdentityId),
    sourceSiteId: String(input.sourceSiteId),
    destinationSiteId: String(input.destinationSiteId),
    reasonCode: String(input.reasonCode),
    reasonNote: String(input.reasonNote || "").trim(),
    requestedEffectiveDate: input.requestedEffectiveDate || null,
    status: "draft",
    version: 1
  };
}

function canAct(transfer, actor) {
  if (!transfer || !actor || !actor.role || !actor.siteId) return false;
  if (["school_admin", "school_director"].includes(actor.role)) {
    return actor.siteId === transfer.sourceSiteId || actor.siteId === transfer.destinationSiteId;
  }
  return actor.role === "guardian" || actor.role === "student";
}

function transition(transfer, nextState, actor, options = {}) {
  assert(transfer && STATES.includes(transfer.status), "Transfert ou état courant invalide.");
  assert(STATES.includes(nextState), "État cible inconnu.");
  assert(actor && actor.role && actor.siteId, "Acteur authentifié requis.");
  assert(canAct(transfer, actor), "Acteur non autorisé pour ce transfert.");
  assert(TRANSITIONS[transfer.status].includes(nextState), "Transition interdite : " + transfer.status + " → " + nextState);

  if (nextState === "destination_accepted" || nextState === "destination_rejected") {
    assert(actor.siteId === transfer.destinationSiteId && ["school_admin", "school_director"].includes(actor.role),
      "Décision réservée à la direction de destination.");
    assert(String(options.note || "").trim(), "Une décision doit être motivée.");
  }
  if (nextState === "ready" || nextState === "blocked") {
    assert(actor.siteId === transfer.sourceSiteId && ["school_admin", "school_director"].includes(actor.role),
      "Validation de sortie réservée à la direction source.");
    if (nextState === "blocked") assert(String(options.note || "").trim(), "Un blocage doit être motivé.");
  }
  if (nextState === "completed") {
    assert(actor.siteId === transfer.sourceSiteId && ["school_admin", "school_director"].includes(actor.role),
      "Confirmation réservée à la direction source.");
    assert(options.destinationAccepted === true && options.sourceCleared === true,
      "Les deux validations doivent être réunies avant confirmation.");
    assert(options.idempotencyKey && String(options.idempotencyKey).trim(),
      "Une clé d'idempotence est obligatoire.");
  }
  if (nextState === "cancelled") assert(String(options.note || "").trim(), "Une annulation doit être motivée.");

  return {
    ...transfer,
    status: nextState,
    version: Number(transfer.version || 0) + 1,
    updatedAt: options.at || new Date().toISOString(),
    lastDecisionNote: options.note ? String(options.note).trim() : null
  };
}

function buildManifest({ identity, academic = [], documents = [], includeHealth = false }) {
  assert(identity && identity.id, "Identité élève requise.");
  return {
    schemaVersion: 1,
    identity: { id: String(identity.id), matricule: identity.matricule || null },
    academic: academic.map(x => ({ year: x.year, level: x.level, result: x.result })),
    documents: documents
      .filter(x => x && x.shareAllowed === true && (includeHealth || x.category !== "health"))
      .map(x => ({ id: String(x.id), category: x.category, version: x.version || 1 })),
    generatedAt: new Date().toISOString()
  };
}

module.exports = { STATES, TRANSITIONS, validateDraft, canAct, transition, buildManifest };
