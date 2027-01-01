# V8 · Facturation, encaissement et comptabilité · Recette

## Parcours Parent et Élève

1. **Parent payeur · Mes factures (P81)** — ne lit que les factures `emise` dont `payeur` est son profil (`z.payeur=p.id`) ou le même compte Auth. Le responsable légal non payeur et l'élève ne reçoivent aucune donnée financière.
2. **Recette bloquante** — base 1000,00 MAD (100000 centimes), remise 100,00 MAD (10000) → net 90000 ; acompte 30000 puis règlement 60000 → `solde_cents = 0`. Le rejeu du même `reference` renvoie `{deja:true}` sans second mouvement.
3. **Direction / Secrétariat · Simulation et émission** — `simuler` est en lecture seule ; `emettre` crée une pièce immuable et son mouvement d'ouverture ; une référence déjà rapprochée dans `reconciliation32` est refusée (aucune seconde dette sur un paiement d'inscription).
4. **Encaissement et avoir** — montant en centimes strictement positif et ≤ solde ; `avoir` crée un mouvement compensatoire sans altérer la pièce émise.
5. **Deux sites** — toutes les requêtes sont bornées à `p.site` via `auth.uid()`.

## Limites

- Calculs en centiers entiers MAD ; **aucune transaction réelle**, aucun stockage de données de carte, aucune intégration prestataire.
- Règles fiscales locales, clôture/réouverture, rapports et comptabilité certifiée : non livrés.
- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
