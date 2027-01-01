# V11 · Point de reprise · Personnel et RH

- **Mode** : série
- **Base** : `opencode/v10-services` @ `a334e9e`
- **Branche** : `opencode/v11-rh`
- **Livré** : schémas `edu_rh11`/`edu_interne11`, `public.edu_rh`, personnes, contrats, affectations, congés, remplacements avec périmètre et révocation, module `rh11.js`, route `DIR11`.
- **Migration** : `202701010024_rh_v11.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` à lancer. SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — variables de paie, export V8 non livrés.
- **Prochaines actions** : appliquer les migrations dans l'ordre, rejouer révocation de remplacement et compte employé-parent ; ouvrir `opencode/v12` ensuite.
