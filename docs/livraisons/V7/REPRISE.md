# V7 · Point de reprise · Évaluations, notes, moyennes et bulletins

- **Mode** : série
- **Base** : `opencode/v6-cours-devoirs` @ `ea5d7af`
- **Branche** : `opencode/v7-evaluations`
- **Livré** : schémas `edu_notes7`/`edu_interne7`, `public.edu_notes`, règles datées, évaluations avec barème/coefficient/version/verrouillage, notes avec `statut` distinct (`note`, `non_note`, `absent`, `dispense`, `attente`) et contrainte « zéro ≠ vide », calcul serveur normalisé /20 et arrondi à 2 décimales (`edu_notes7.moyenne_identite`), publication indépendante des évaluations et bulletins, module `notes7.js`, routes `DIR71`/`ENS71`/`E71`/`P71`.
- **Migration** : `202701010020_notes_v7.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` **RÉUSSI** ; SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — PDF bulletin avec identité visuelle, import Excel/Massar et conseil de classe non encore livrés.
- **Prochaines actions** : vérifier le calcul 8/10 coeff 1 + 12/20 coeff 2 = 13,33/20 sur base isolée, rejouer refus de lecture des brouillons et publication indépendante ; ouvrir `opencode/v8` ensuite.
