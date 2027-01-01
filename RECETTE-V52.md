# V5.2 · Affectations · Recette

## Parcours Parent et Élève

1. **Parent · Emploi du temps** — consulte uniquement les séances publiées pour l'enfant lié ; aucune donnée d'affectation interne (enseignants d'autres classes, contraintes, salles mutualisées) n'est exposée.
2. **Élève · Emploi du temps** — voit ses propres cours, horaires, salles et professeurs ; le module `DIR52` est réservé à la direction.
3. **Direction · Affectations** — depuis Accueil, ouvre « Affectations ». Chaque ligne relie année + site + niveau + classe (`classes32`) + matière + enseignant + volume horaire + durée + salles + contraintes.
4. **Direction · cohérence serveur** — la création refuse : classe d'un autre site, année ou niveau divergents, enseignant d'un autre site ou d'une autre fonction, matière/groupe/salle non référencés, volume hors 1–40 h ou durée hors 15–240 min.
5. **Direction · modification avec version** — modifier volume, durée ou contraintes exige le numéro de version courant et un motif ; une modification concurrente est refusée (« Affectation modifiée, actualisez »).
6. **Direction · archivage** — archive sans suppression physique, avec motif et journal dans `edu_org51.journal51`.
7. **Deux sites d'un groupe** — `direction.agdal` ne voit et ne modifie que les affectations de `agdal` ; `direction.sale` est isolée.

## Limites

- Coenseignement, groupes alternés, salle mutualisée explicite et contraintes multisite sans fuite de planning : à compléter en V5.3/V5.4.
- Aucun contrôle de chevauchement d'horaires dans cette tranche (V5.4).
- Migration **écrite, non appliquée** au DEV partagé ; scénarios navigateur **NON TESTÉS**.
