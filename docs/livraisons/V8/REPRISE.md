# V8 · Point de reprise · Facturation, encaissement et comptabilité

- **Mode** : série
- **Base** : `opencode/v7-evaluations` @ `2a9099c`
- **Branche** : `opencode/v8-finance`
- **Livré** : schémas `edu_fin8`/`edu_interne8`, `public.edu_finance`, tarifs datés en MAD centimes, factures immuables une fois émises, `edu_interne8.solde_cents`, encaissements idempotents par référence unique, mouvement compensatoire `avoir`, réconciliation `edu_fin8.reconciliation32` empêchant une seconde dette sur un paiement d'inscription déjà encaissé, séparation payeur / responsable légal non payeur / élève, module `finance8.js`, routes `DIR81`/`P81`.
- **Migration** : `202701010021_finance_v8.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` **RÉUSSI** ; SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — exécution SQL et recette navigateur absentes ; mineur — prestataire de paiement, rapports, clôture/réouverture et comptabilité certifiée non livrés.
- **Prochaines actions** : vérifier la recette 1000 MAD − 100 remise − 300 acompte − 600 = 0 et le rejeu sans doublon ; ouvrir `opencode/v9` ensuite.
