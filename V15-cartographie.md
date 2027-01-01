# V15 · Cartographie des parcours et des écarts

## Parcours livrés (V4.8 → V14)

| Version | Parcours | Statut local | Tests SQL/navigateur | Écart à combler |
|---|---|---|---|---|
| V4.8 | Audit liens Auth, mandats, documents, révocation | Livré (code + tests statiques) | NON TESTÉ | Exécution SQL sur base isolée, recette navigateur |
| V5.1 | Référentiels d'organisation, calendriers, classes/places | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V5.2 | Affectations avec contrôle référentiel et version | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V5.3–V5.5 | Planning, conflits bloquants, publication versionnée | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V6 | Cours, devoirs, remises idempotentes, corrections | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V7 | Évaluations, notes, moyennes, bulletins | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V8 | Facturation, encaissements idempotents, avoirs | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V9 | Communication, notifications transactionnelles | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V10 | Transport, cantine, garderie, activités | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V11 | Personnel et ressources humaines | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V12 | Paramétrage, rôles, permissions, identité visuelle | Livré | NON TESTÉ | Exécution SQL, recette navigateur |
| V13 | Super Admin, clients, abonnements | Livré | NON TESTÉ | Exécution SQL, recette navigateur, compte super_admin |
| V14 | PWA manifest + service worker | Livré | NON TESTÉ | Tests navigateur mobile, appareils physiques |

## Versions non couvertes

| Version | Motif |
|---|---|
| V4.3 | Reporté sans date (dossier scolaire et parcours académique) |
| V1–V4.2 | Versions antérieures, conservées en l'état |

## Cloisonnement vérifié par conception

- Chaque fonction serveur est bornée à `auth.uid()` et au `site` du demandeur.
- Aucun écran ne déduit un droit d'un intitulé.
- Les données d'un client ne sont jamais accessibles depuis un autre client (séparation par `school_id`/`site_id`).
- Les mandats familiaux sont par enfant et révocables ; la révocation est effective immédiatement.
- Aucune donnée sensible (médicale, financière) n'est exposée dans les notifications d'écran verrouillé.
