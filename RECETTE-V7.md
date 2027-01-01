# V7 · Évaluations, notes et bulletins · Recette

## Parcours Parent et Élève

1. **Élève · Mes notes publiées (E71)** — ne lit que les notes `publie` de sa propre identité (`u.eleve=p.id`) et les bulletins `publie`. Aucun brouillon, aucune note d'un autre élève.
2. **Parent · Notes de mes enfants (P71)** — lecture sous mandat `scolarite` actif pour l'enfant sélectionné ; pas de classement public.
3. **Enseignant · Saisie** — saisit une valeur comprise entre 0 et le barème, ou un statut `non_note`, `absent`, `dispense`, `attente` sans valeur. Une note zéro reste une note et entre dans la moyenne ; les autres statuts sont exclus du calcul.
4. **Direction · contrôle et publication** — `valider`, `publier_evaluation`, `verrouiller` et `publier_bulletin` sont distincts : la publication d'une évaluation ne publie pas le bulletin.
5. **Calcul traçable** — `edu_notes7.moyenne_identite` normalise chaque valeur vers /20 (`valeur*20/bareme`), applique les coefficients et arrondit à 2 décimales avec `numeric`. Exemple : 8/10 coeff 1 et 12/20 coeff 2 → (16×1 + 12×2)/3 = **13,33/20**. Division par zéro protégée par `sum(e.coefficient)>0`.

## Limites

- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
- Bulletins PDF personnalisés, import Excel/Massar, mentions, rattrapages et historique de réédition : non livrés dans cette tranche.
