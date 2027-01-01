# V10 · Transport, cantine, garderie et activités · Recette

## Parcours Parent et Élève

1. **Parent · Services (P101)** — ne voit que les offres activées pour son site et les inscriptions des enfants couverts par un mandat `gestion` ou `sortie` actif. Aucune inscription automatique : une prestation payante exige la case `autorise` et le mandat de gestion.
2. **Élève · Mes services (E101)** — consulte ses seules inscriptions (`u.eleve=p.id`) et leurs horaires.
3. **Capacité atomique** — `inscrire` verrouille l'offre (`for update`) : si `count(inscrit) < capacite` alors `inscrit`, sinon `attente`. `cle_idempotence` empêche le double dépôt après perte réseau.
4. **Garderie · contrôle de remise** — le pointage `depart` vérifie à l'instant un lien `liens42` actif avec `'sortie'=any(droits)` ; à défaut, `Remise refusée`. Un contact d'urgence ne vaut pas autorisation de sortie.
5. **Quatre options séparées** — `parametres` active chaque module indépendamment ; une offre d'un module désactivé disparaît de `lire`.
6. **Aucune géolocalisation** — ni position publique ni suivi GPS ; aucune donnée médicale copiée dans la cantine.

## Limites

- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
- Circuits/arrêts, menus, stocks, promotion automatique de la liste d'attente et règles tarifaires V8 : non livrés dans cette tranche.
