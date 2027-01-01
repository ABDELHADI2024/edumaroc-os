# V6 · Point de reprise · Cours, devoirs, remises et corrections

- **Mode** : série
- **Base** : `opencode/v5-3-planning` @ `d193321`
- **Branche** : `opencode/v6-cours-devoirs`
- **Livré** : schémas `edu_cours6`/`edu_interne6`, `public.edu_cours`, devoirs avec échéance/tolérance/tentatives/retard/hors ligne, remises idempotentes par `cle_idempotence`, corrections avec commentaire privé/public diffusé uniquement après publication, séparation stricte des copies par identité, module `cours6.js`, routes `DIR61`/`ENS61`/`E61`/`P61`.
- **Migration** : `202701010019_cours_v6.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` **RÉUSSI** ; SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — cahier de textes détaillé, bibliothèque par matière et pièces privées Storage non encore branchées.
- **Prochaines actions** : appliquer les migrations dans l'ordre, rejouer idempotence (double clic / perte réseau), échéance dépassée, non-accès aux copies d'autrui et correction non diffusée ; ouvrir `opencode/v7` ensuite.
