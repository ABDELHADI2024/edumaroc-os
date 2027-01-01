# V15 · Point de reprise · Validation générale et préparation de production

- **Mode** : série (dernière version)
- **Base** : `opencode/v14-mobile` @ `26b705a`
- **Branche** : `opencode/v15-production`
- **Livré** : `V15-cartographie.md`, `V15-matrice-droits.md`, `V15-dossier-decision.md`, `RECETTE-V15.md`
- **Migration** : aucune (V15 est de la validation et de la documentation)
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` à lancer. Tests SQL et navigateur sur `edumaroc-dev` **NON TESTÉS** (mêmes limites que V4.8 à V14).
- **Points ouverts** : majeurs — toutes les migrations V4.8 à V14 non appliquées, aucun test navigateur/appareil physique ; verdict BLOQUÉ pour la production.
- **Prochaines actions** : revue indépendante par ChatGPT, exécution des migrations sur base de test, recette navigateur, dossier de décision validé par le propriétaire.
