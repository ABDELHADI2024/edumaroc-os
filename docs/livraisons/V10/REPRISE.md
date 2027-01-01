# V10 · Point de reprise · Transport, cantine, garderie et activités

- **Mode** : série
- **Base** : `opencode/v9-communication` @ `8135f66`
- **Branche** : `opencode/v10-services`
- **Livré** : schémas `edu_serv10`/`edu_interne10`, `public.edu_services`, 4 modules activables indépendamment, offres avec capacité et tarif en centimes, inscription atomique avec liste d'attente et `cle_idempotence`, pointages, contrôle d'autorisation de sortie à la remise en garderie (`liens42` actif + `'sortie'`), aucun suivi géographique public, aucune inscription automatique à une prestation payante, module `services10.js`, routes `DIR101`/`P101`/`E101`.
- **Migration** : `202701010023_services_v10.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` **RÉUSSI** ; SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — circuits/arrêts détaillés, menus, stocks, listes d'attente promues automatiquement et tarification V8 branchée non livrés.
- **Prochaines actions** : vérifier dernière place simultanée, liste d'attente, remise refusée et séparation des 4 options ; ouvrir `opencode/v11` ensuite.
