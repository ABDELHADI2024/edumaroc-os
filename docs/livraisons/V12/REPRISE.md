# V12 · Point de reprise · Paramétrage et délégations

- **Mode** : série
- **Base** : `opencode/v11-rh` @ `34fdd4d`
- **Branche** : `opencode/v12-config`
- **Livré** : schémas `edu_cfg12`/`edu_interne12`, `public.edu_config12`, modules, rôles, permissions, assignations, identité visuelle, audit, module `config12.js`, route `DIR12`.
- **Migration** : `202701010025_config_v12.sql` (**écrite, NON appliquée**).
- **Tests** : à lancer `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs`. SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — simulation de droits effectifs non livré.
- **Prochaines actions** : appliquer les migrations dans l'ordre, rejouer suspension de rôle et identité visuelle ; ouvrir `opencode/v13` ensuite.
