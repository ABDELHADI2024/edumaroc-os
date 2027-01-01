# V5.3–V5.5 · Point de reprise · Planning, conflits et publication

- **Mode** : série
- **Base** : `opencode/v5-2-affectations` @ `f6fe64b`
- **Branche** : `opencode/v5-3-planning`
- **Chaîne** : `develop` (504afa8) ← `opencode/v4-8-coherence` ← `opencode/v5-1-referentiels` ← `opencode/v5-2-affectations` ← `opencode/v5-3-planning`
- **Livré** : `edu_org51.seances`, `seance_exceptions`, `publications`, `edu_interne51.conflits53` (chevauchement enseignant/salle/classe, capacité, jour fermé, semaine A/B), `public.edu_planning` (publication versionnée, lecture Parent/Élève limitée aux séances publiées et à l'enfant/classes liées), écran `DIR53`/`P53`/`E53`, module `organisation51.js`.
- **Migrations** : `202701010018_planning_v53.sql` (**écrite, NON appliquée**).
- **Tests** : `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` **RÉUSSI**. SQL et navigateur sur `edumaroc-dev` **NON TESTÉS**.
- **Points ouverts** : majeurs — aucune exécution SQL ni recette navigateur ; mineur — import Excel planning et exports PDF individuels non livrés.
- **Prochaines actions** : appliquer les migrations V4.8→V5.3 dans l'ordre sur base isolée, rejouer conflits chevauchants, publication, refus Parent/Élève sur brouillons et refus intersites ; ouvrir `opencode/v6` ensuite.
