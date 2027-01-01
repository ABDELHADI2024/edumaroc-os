# V14 · Point de reprise · Applications iOS et Android

- **Mode** : série
- **Base** : `opencode/v13-superadmin` @ `2f05c66`
- **Branche** : `opencode/v14-mobile`
- **Livré** : `manifest.json`, `service-worker.js`, intégration PWA dans `EduMaroc-Connecte.html` (manifest + enregistrement service worker), choix d'intégration documenté.
- **Migration** : aucune (V14 est principalement front-end et documentation).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` à lancer. Tests navigateur mobile et appareils physiques **NON TESTÉS** (pas d'environnement mobile).
- **Points ouverts** : majeurs — matrice de tests mobile et tests sur appareils physiques absents ; mineur — build natif iOS/Android et signature non traités.
- **Prochaines actions** : vérifier l'intégration PWA dans le HTML, ouvrir `opencode/v15` ensuite.
