# V13 · Point de reprise · Super Admin, clients et abonnements

- **Mode** : série
- **Base** : `opencode/v12-config` @ `167091a`
- **Branche** : `opencode/v13-superadmin`
- **Livré** : schémas `edu_saas13`/`edu_interne13`, `public.edu_saas`, clients, sites, abonnements, offres catalogue, facturation SaaS simulée, activation, fonction `edu_saas13.est_super_admin`, module `saas13.js`, route `SA13`.
- **Migration** : `202701010026_saas_v13.sql` (**écrite, NON appliquée**).
- **Tests** : à lancer `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs`. SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL, recette navigateur et compte `super_admin` absents ; mineur — assistant d'accueil et export de sortie non livrés.
- **Prochaines actions** : appliquer les migrations dans l'ordre, rejouer création de client/site/abonnement et suspension de site ; ouvrir `opencode/v14` ensuite.
