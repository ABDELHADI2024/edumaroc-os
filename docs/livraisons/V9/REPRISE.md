# V9 · Point de reprise · Communication et notifications

- **Mode** : série
- **Base** : `opencode/v8-finance` @ `1fc2017`
- **Branche** : `opencode/v9-communication`
- **Livré** : schémas `edu_comm9`/`edu_interne9`, `public.edu_communication`, messages brouillon/programmé/publié, `destinataires_autorises` (dédupliqué par profil, mandat actif), re-vérification des droits à la publication et suppression des mandats révoqués entre programmation et envoi, notifications transactionnelles à clé unique `(destinataire, cle_evenement)` au contenu générique, accusé de lecture, module `communication9.js`, routes `DIR91`/`P91`/`E91`.
- **Migration** : `202701010022_communication_v9.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` **RÉUSSI** ; SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — adaptateurs courriel/SMS/push, file de reprise à 3 tentatives et modération non livrés.
- **Prochaines actions** : appliquer les migrations dans l'ordre, rejouer révocation entre programmation et envoi et absence de doublon ; ouvrir `opencode/v10` ensuite.
