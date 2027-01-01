# EduMaroc OS · revue indépendante V4.8 à V15

**Production bloquée.** Branche revue/v48-v15 issue de 48a7d78. Les 14 branches de livraison suivent develop 504afa8. Le fichier branches.json indique la référence, le SHA complet, les commits en avance et en retard sur la base précédente. V4.3 reste reportée.

## Décision et périmètre

12 migrations nouvelles trouvées pour 12 RPC métier, contre 13 annoncées. Les fichiers non appliqués ont été réordonnés après la V4.7, de 20270101210015 à 20270101210026. Les corrections portent notamment sur les agrégats V4.8 et V13, la syntaxe V7 à V9, l’unicité conditionnelle V10, les droits par enfant, les contrôles de site, la navigation et le cache. Les migrations historiques restent en place.

La base temporaire utilise les données fictives du dépôt. Les requêtes passent par le rôle authenticated avec identité simulée. Les refus portent sur des opérations choisies depuis Salé et Riad vers Agdal. Une exception métier générique est admise par certains tests. Ces résultats ne prouvent pas chaque politique RLS ni chaque motif de refus. Les vues Chromium utilisent un relais vers les RPC SQL avec Auth et HTTP simulés. Les captures et parcours couvrent une sélection de boutons, sans validation exhaustive du design.

## Roadmap à terminer avant validation

- V4.8 · Audit, mandats, révocation et fratrie testés. Réconcilier tous les rattachements réels Auth, documents et transferts.
- V5 · Référentiels, affectations, conflits et publication testés. Compléter les exceptions et la planification automatique.
- V6 · Remise, doublon et correction privée testés. Vérifier les pièces jointes et la restitution avec Storage réel.
- V7 · Bulletin et moyenne 13,33 vérifiés. Finaliser PDF et formats Massar sur modèles validés.
- V8 · Facture de 1 000 MAD, avoir de 100, règlements de 300 et 600 et rejeu contrôlés. Rapprochement bancaire et paiements réels en attente.
- V9 · Annonces de classe internes et retrait du dernier mandat contrôlés. Envois externes à qualifier.
- V10 · Cantine et réinscription testées. Recetter séparément transport, garderie, activités et inscriptions concurrentes.
- V11 · Contrat et suspension testés. Compléter les parcours RH et les droits sur les données individuelles.
- V12 · Rôles et délégations enregistrés. Appliquer systématiquement les permissions personnalisées dans les RPC et vérifier chaque identité visuelle.
- V13 · Console séparée et cycle d’abonnement testés sur catalogue fictif. Relier le provisionnement des écoles, les responsables et les modules souscrits aux accès effectifs. Aucun Super Admin réel créé.
- V14 · Coque PWA hors ligne vérifiée. Tester Safari, Firefox, iOS et Android physiques. Aucune application native livrée.
- V15 · Recette locale uniquement. Valider Auth, PostgREST, Storage, isolation complète, charge, sauvegarde et restauration sur un environnement Supabase dédié avant décision.

## Reproduction à la racine du dépôt

Installer Python avec Playwright et Chromium, Node et npm. CHROME peut désigner un exécutable Chromium local. La première série utilise PGlite. Pour la seconde installer PostgreSQL 17 avec pg_config, utiliser un compte non root et libérer le port local 55479.

```sh
python build.py
python build_connected.py
node tests.cjs
node tests/connected.cjs
npm ci --prefix tests/revue --ignore-scripts
node tests/revue/controle.mjs
node tests/revue/historique.mjs
mkdir -p evidence
python tests/revue/navigateur.py
python tests/revue/pwa.py
bash tests/revue/postgres.sh node tests/revue/historique.mjs
bash tests/revue/postgres.sh python tests/revue/navigateur.py
```

Chaque instance native est créée dans un répertoire temporaire puis arrêtée et supprimée en sortie. Aucun retour arrière à exécuter sur edumaroc-dev, consulté en lecture seule au niveau de la migration 20270101174102. Avant toute application partagée, cloner dans un environnement sans données personnelles, vérifier les prérequis historiques, prendre un instantané restaurable, appliquer en ordre puis rejouer les tests avec des comptes réels de recette. En cas d’échec, restaurer cet instantané et contrôler les versions avant reprise. Ne jamais charger les fixtures de recette dans un projet partagé.

Le HTML connecté nécessite les nouvelles RPC. Utiliser le ZIP servi en HTTPS ou localhost pour la PWA avec son manifeste et son service worker. Le rapport autonome reste consultable sans serveur.
