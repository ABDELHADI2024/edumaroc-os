## Revue V4.8 à V15 · Production bloquée

12 migrations validées en base isolée, 42 contrôles SQL, 8 recettes historiques et 28 vues Chromium. Auth simulée. Priorités restantes — droits V12, activation effective V13 et recette Supabase avec comptes de test. V4.3 reportée. Les indications historiques ci-dessous sont à lire avec la [roadmap révisée](docs/livraisons/REVUE/REPRISE.md) et les [preuves](docs/livraisons/REVUE/preuves.txt).

# V15 · Dossier de décision · Préparation de production

## État de la livraison

Toutes les versions V4.8 à V14 sont développées sur des branches Git distinctes issues de `develop` (504afa8), sans fusion dans `main` ni `develop`, sans déploiement en production.

| Branche | SHA | Version |
|---|---|---|
| opencode/v4-8-coherence | 845a481 | V4.8 tranche 1 |
| opencode/v5-1-referentiels | b1cb10e | V5.1 |
| opencode/v5-2-affectations | f6fe64b | V5.2 |
| opencode/v5-3-planning | d193321 | V5.3–V5.5 |
| opencode/v6-cours-devoirs | ea5d7af | V6 |
| opencode/v7-evaluations | 2a9099c | V7 |
| opencode/v8-finance | 1fc2017 | V8 |
| opencode/v9-communication | 8135f66 | V9 |
| opencode/v10-services | a334e9e | V10 |
| opencode/v11-rh | 34fdd4d | V11 |
| opencode/v12-config | 167091a | V12 |
| opencode/v13-superadmin | 2f05c66 | V13 |
| opencode/v14-mobile | 26b705a | V14 |

## Risques résiduels (à traiter avant tout pilote)

1. **Aucune migration SQL n'a été appliquée** sur `edumaroc-dev` (kosfzocxrqqpnonpmqeg). L'accès dashboard Supabase n'est pas disponible dans cet environnement. Chaque migration doit être exécutée sur une base de test isolée avec un plan de retour.
2. **Aucun test sur navigateur réel ni sur appareil physique** n'a été effectué. Les tests locaux (`node tests.cjs`, `node tests/connected.cjs`) ne couvrent que la génération statique et la logique en mémoire.
3. **V4.3 est reporté** sans date (dossier scolaire et parcours académique).
4. **V14** : aucune publication en boutique, aucun certificat, aucun test sur appareil physique.
5. **Pas de compte `super_admin` provisionné** pour tester V13.

## Conditions de lancement (bloquantes)

- Exécuter les 13 migrations dans l'ordre sur une base de test isolée.
- Rejouer tous les scénarios métiers et les refus intersites.
- Vérifier le cloisonnement de chaque page, API, fichier, recherche, export, compteur, notification.
- Faire valider les obligations juridiques locales par les responsables compétents.
- Obtenir une décision humaine explicite séparée pour toute mise en production.

## Verdict

**BLOQUÉ** — aucune mise en production ne peut être déclarée sans les preuves d'exécution SQL et de recette navigateur sur un environnement de test autorisé, et sans la revue indépendante de ChatGPT.
