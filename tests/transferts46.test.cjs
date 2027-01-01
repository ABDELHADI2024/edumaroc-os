"use strict";
const assert = require("node:assert/strict");
const { validateDraft, transition, buildManifest } = require("../transferts46");

const draft = validateDraft({
  studentIdentityId: 41, sourceSiteId: "ECOLE-A", destinationSiteId: "ECOLE-B",
  reasonCode: "family_move", requestedEffectiveDate: "2027-02-01"
});
assert.equal(draft.status, "draft");
assert.throws(() => validateDraft({studentIdentityId: 1, sourceSiteId: "A", destinationSiteId: "A", reasonCode: "x"}), /différente/);

const source = { role: "school_director", siteId: "ECOLE-A" };
const destination = { role: "school_admin", siteId: "ECOLE-B" };
let t = transition(draft, "submitted", source, {at:"2027-01-01T10:00:00Z"});
t = transition(t, "destination_review", destination, {at:"2027-01-01T10:01:00Z"});
assert.throws(() => transition(t, "destination_accepted", source, {note:"OK"}), /destination/);
t = transition(t, "destination_accepted", destination, {note:"Place confirmée"});
t = transition(t, "source_review", source);
t = transition(t, "ready", source);
assert.throws(() => transition(t, "completed", source, {destinationAccepted:true,sourceCleared:true}), /idempotence/);
t = transition(t, "completed", source, {destinationAccepted:true,sourceCleared:true,idempotencyKey:"transfer-41"});
assert.equal(t.status, "completed");
assert.throws(() => transition(t, "draft", source), /interdite/);

const manifest = buildManifest({
  identity:{id:41,matricule:"M-41"},
  academic:[{year:"2026/2027",level:"CE2",result:"admis"}],
  documents:[
    {id:"d1",category:"school",shareAllowed:true,version:2},
    {id:"d2",category:"health",shareAllowed:true,version:1},
    {id:"d3",category:"identity",shareAllowed:false,version:1}
  ]
});
assert.deepEqual(manifest.documents.map(x=>x.id), ["d1"]);
console.log("V4.6 domain tests: OK (validation, transitions, role/site guard, idempotence, manifest minimization)");
