# REMISE · Mode série · Session du 1er janvier 2027

## Versions et tranches

| Version | Tranche | Branche | Base | SHA livré | Statut |
|---|---|---|---|---|---|
| V4.8 · Intégrité et cohérence | Tranche 1 · liens Auth, mandats par enfant, documents, détail, révocation | `opencode/v4-8-coherence` | `develop` @ `504afa8` | `845a481` | Locale vérifiée · SQL et navigateur NON TESTÉS |
| V5.1 · Référentiels d'organisation | Référentiels, calendriers, classes/places source unique | `opencode/v5-1-referentiels` | `opencode/v4-8-coherence` @ `845a481` | `b1cb10e` | Locale vérifiée · SQL et navigateur NON TESTÉS |
| V5.2 · Affectations | Affectations direction, contrôle référentiel, version + remise | `opencode/v5-2-affectations` | `opencode/v5-1-referentiels` @ `b1cb10e` | `456018d` → `90bdbb6` (remise) | Locale vérifiée · SQL et navigateur NON TESTÉS |

**Chaîne exacte des bases** : `develop` (504afa8) ← `opencode/v4-8-coherence` ← `opencode/v5-1-referentiels` ← `opencode/v5-2-affectations`. Aucune fusion dans `main` ou `develop`, aucun déploiement, aucune PR fusionnée. Dépôt : `ABDELHADI2024/edumaroc-os`. Projet de développement confirmé par le propriétaire : `edumaroc-dev` (`kosfzocxrqqpnonpmqeg`).

**Liens de création de PR brouillon** (API GitHub inaccessible depuis cet environnement : TLS timeout) :
- https://github.com/ABDELHADI2024/edumaroc-os/pull/new/opencode/v4-8-coherence
- https://github.com/ABDELHADI2024/edumaroc-os/pull/new/opencode/v5-1-referentiels
- https://github.com/ABDELHADI2024/edumaroc-os/pull/new/opencode/v5-2-affectations

## Parcours

| Rôle et périmètre | Chemin et boutons | Attendu | Observé | Preuve |
|---|---|---|---|---|
| Direction · DIR48 | Accueil → Qualite des donnees → Voir le détail → Révoquer / Réactiver | Vue générale, anomalies, détail enfant, révocation motivée | Code livré et contrôles statiques locaux RÉUSSI ; exécution réelle NON TESTÉE | `RECETTE-V48.md`, `node tests.cjs` |
| Parent · P24 / Élève · E32 | Documents de mes enfants / Mes documents | Mandat actif, publication vérifiée, révocation immédiate | Non rejoué sur Auth de test | `RECETTE-V48.md` · NON TESTÉ |
| Direction · DIR51 | Accueil → Organisation | Calendriers, listes administrables, classes32/cycle32 | Code livré, tests locaux RÉUSSI ; SQL/navigateur NON TESTÉS | `RECETTE-V51.md`, `node tests/connected.cjs` |
| Direction · DIR52 | Accueil → Affectations | Année/site/niveau/classe/matière/enseignant/volume, version | Code livré, tests locaux RÉUSSI ; SQL/navigateur NON TESTÉS | `RECETTE-V52.md` |
| Parent/Élève · isolation | Aucune route DIR48/51/52 | Aucun accès aux référentiels et affectations | Catalogue vérifié par `tests.cjs` (rôle direction) | `node tests.cjs` |

## Changements

- **Sources** : `dossiers47.js` (mode `audit`), `organisation51.js` (nouveau), `connected.js`, `build.py`, `build_connected.py`, `tests.cjs`.
- **Catalogues régénérés** : `ROUTES.json`, `PERMISSIONS.json`, `DATA-MAPPING.json`, `WORKFLOWS.json` (`DIR48`, `DIR51`, `DIR52`), `EduMaroc-Assiduite.html`, `EduMaroc-Connecte.html`.
- **Migrations écrites dans l'ordre, AUCUNE appliquée** :
  1. `202701010015_audit_liens_mandats_documents_v48.sql` — schéma `edu_audit48`, 7 fonctions bornées au site et `auth.uid()`, journalisation `actions42`, révocation réversible.
  2. `202701010016_organisation_v51.sql` — schémas `edu_org51` / `edu_interne51`, `public.edu_organisation`, calendriers, jours ouvrés, référentiels, journal ; `classes32` et `cycle32` conservés comme source unique.
  3. `202701010017_affectations_v52.sql` — `edu_org51.affectations`, `public.edu_affectations`, contrôle référentiel/site, modification versionnée, archivage.
- **Retour arrière** : dropping des schémas `edu_audit48`, `edu_org51`, `edu_interne51` ; aucun champ existant modifié, aucune migration déjà appliquée réécrite.
- **Décisions prises sans directive explicite** : isolation de chaque fonction d'audit au site de la direction (aucune lecture inter-clients) ; motif obligatoire et confirmation avant révocation ; archivage logique sans suppression ; calendrier par défaut `Africa/Casablanca`. À confirmer par ChatGPT.
- **Aucun secret** dans le dépôt, le HTML ou les rapports.

## Tests

| Scénario | Commande / outil | Base et navigateur | Résultat réel |
|---|---|---|---|
| Construction prototype + catalogues | `python build.py` | locale | **RÉUSSI** |
| Construction HTML connecté | `python build_connected.py` | locale | **RÉUSSI** |
| 160 pages, scénarios, V4.8/V5.1/V5.2 | `node tests.cjs` | locale VM | **RÉUSSI** |
| Connexion et 5 profils simulés | `node tests/connected.cjs` | locale VM | **RÉUSSI** |
| Exécution des 3 migrations | SQL Editor | `edumaroc-dev` / base isolée | **NON TESTÉ** |
| Recette navigateur et refus intersites | Playwright | `edumaroc-dev` | **NON TESTÉ** |

Les tests locaux ne prouvent pas le fonctionnement en production. Aucune donnée fictive persistante créée sur `edumaroc-dev`.

## Points ouverts

1. **Majeur · Exécution SQL absente** : accès dashboard Supabase non disponible pour cet agent ; 3 migrations écrites et relues mais non exécutées. Reproduction : lancer l'éditeur SQL sur une base de test isolée dans l'ordre ci-dessus. Correction tentée : relecture des jointures, `auth.uid()`, bornes de site, suppression du `prompt()` natif. Test manquant : exécution SQL, contraintes et politiques réelles.
2. **Majeur · Recette navigateur absente** : comptes Auth de test et session Supabase non accessibles. Test manquant : P24/E32 après révocation, DIR48/51/52, refus intersites, largeurs 360/390/768/1440.
3. **Mineur · PR brouillon non créées** : `gh` a échoué sur `api.github.com` (TLS handshake timeout) ; les liens de création sont fournis ci-dessus.
4. **PérimètreV4.8 partiel** : invariants fiches/inscriptions/classes/places/soldes, V4.5/V4.6/V4.7 approfondis et règles versionnées restent à livrer.
5. **Périmètre V5 partiel** : V5.3 planning, V5.4 conflits/propositions, V5.5 publication/mobile. V4.3 reste reportée sans date.

## Message final à transmettre à ChatGPT

Contrôle EduMaroc OS versions V4.8 tranche 1, V5.1 et V5.2 dans ABDELHADI2024/edumaroc-os. Bases develop 504afa8, opencode/v4-8-coherence 845a481, opencode/v5-1-referentiels b1cb10e, livraison opencode/v5-2-affectations 456018d,SHA final avec remise 90bdbb6. Lis RECETTE-V48.md, RECETTE-V51.md, RECETTE-V52.md et docs/livraisons/V4.8/REPRISE.md, V5.1/REPRISE.md, V5.2/REPRISE.md. Compare les changements, applique les trois migrations dans l'ordre sur un environnement de test autorisé, vérifie les fonctions edu_audit48, edu_organisation et edu_affectations, reproduis les scénarios métier et les refus intersites, corrige directement les anomalies sur une branche de correction, ajoute des tests de régression et publie les correctifs sur GitHub sans fusionner dans main ni déployer. Donne le verdict et les preuves.
