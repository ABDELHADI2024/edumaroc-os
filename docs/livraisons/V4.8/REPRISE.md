# V4.8 · Point de reprise · Tranche 1

## État

- **Version** : V4.8 · Intégrité et cohérence
- **Mode** : série (V4.8 → V5 → … → V15)
- **Base** : `develop` @ `504afa8` (référence historique V4.7)
- **Branche** : `opencode/v4-8-coherence`
- **Date** : 1er janvier 2027
- **Tranche terminée** : 1 · Audit des liens Auth, mandats par enfant et documents, écran de détail et tests de révocation
- **Tranches restantes** : 2 · invariants fiches/inscriptions/classes/places/soldes ; 3 · V4.5 documents approfondis ; 4 · V4.6 transferts ; 5 · V4.7 fusions ; 6 · règles versionnées et recette bloquante complète

## Fichiers modifiés

- `supabase/migrations/202701010015_audit_liens_mandats_documents_v48.sql` (écrite, **non appliquée** au DEV partagé)
- `dossiers47.js` : mode `audit`, écran Qualité des données, vue générale, anomalies, détail enfant, révocation/réactivation de mandat
- `build.py` : route `DIR48` ajoutée au catalogue connecté
- `ROUTES.json`, `PERMISSIONS.json`, `DATA-MAPPING.json`, `WORKFLOWS.json` : entrée `DIR48` régénérée
- `tests.cjs` : contrôles de cohérence V4.8 (catalogs, migration, fonctions frontend, absence de `prompt`)
- `RECETTE-V48.md`, `docs/livraisons/V4.8/REPRISE.md`
- `MASTER-BRAIN.md`, `ROADMAP.md`, `PROGRESS.md`, `CHANGELOG.md`, `TESTS.md`, `README.md`

## Migrations

| Migration | Statut | Environnement | Retour arrière |
|---|---|---|---|
| `202701010015_audit_liens_mandats_documents_v48.sql` | **écrite, NON TESTÉE sur base Supabase** | aucun | suppression du schéma `edu_audit48` (`drop schema edu_audit48 cascade`) ; les révocations restent journalisées dans `edu_demo.actions42` et sont réversibles par `reactiver_mandat_enfant` |

**Autorisation requise avant application** : l'application au DEV partagé `kosfzocxrqqpnonpmqeg` exige l'accès dashboard du propriétaire, un essai préalable et un plan de retour. Aucune clé secrète n'est stockée dans le dépôt.

## Tests

| Scénario | Commande | Résultat réel |
|---|---|---|
| Construction reproductible prototype | `python build.py` | **RÉUSSI** |
| Régression locale 160 pages + scénarios + V4.8 | `node tests.cjs` | **RÉUSSI** (160/160 pages, scénarios partagés, appel, catalogs/migration/fonctions) |
| Fonctions SQL `edu_audit48.*` sur base isolée | — | **NON TESTÉ** (pas d'accès dashboard/DB) |
| Chimie navigateur `DIR48`, révocation, isolation intersites | — | **NON TESTÉ** (pas d'accès aux comptes Auth de test) |

## Problèmes ouverts

- **Majeur** : aucune exécution SQL réelle sur `edumaroc-dev`; la syntaxe et les jointures sont relues mais non prouvées. Prochain pas : exécuter la migration dans une base de test isolée puis rejouer `tests/dossiers47.py` et un scénario de révocation.
- **Mineur** : l'écran Qualité des données n'expose pas encore l'historique complet des révocations ni les catégories V4.5/V4.6/V4.7 (tranches suivantes).

## Prochain scénario exact

1. Sur une base de test isolée, exécuter `202701010015_audit_liens_mandats_documents_v48.sql`.
2. Avec le compte `direction.agdal`, ouvrir Accueil → Qualité des données (`DIR48`), vérifier la vue générale et le détail d'un enfant.
3. Insérer un lien `liens42` expiré, un lien suspendu, un `edu_doc_student_links` actif et un document orphelin fictifs ; rejouer l'analyse, vérifier la détection sans duplication.
4. Révoquer un mandat actif via `revoquer_mandat_enfant`, vérifier depuis le compte parent que `edu_dossiers('docs','lire',{})` ne renvoie plus les documents de cet enfant, puis réactiver et revérifier.
5. Vérifier le refus intersites : `direction.agdal` ne peut pas lire ni révoquer un mandat de `sale`.

## Commande de reprise

```powershell
git checkout opencode/v4-8-coherence
python build.py
node tests.cjs
```
