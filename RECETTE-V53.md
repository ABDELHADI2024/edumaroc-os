# V5.3–V5.5 · Planning, conflits et publication · Recette

## Parcours Parent et Élève

1. **Parent · Emploi du temps publié (P53)** — `edu_planning('lire',{enfant})` renvoie uniquement les séances `publie` de la classe de l'enfant couvert par un mandat `scolarite` actif. Aucun brouillon, aucune salle d'une autre école.
2. **Élève · Mon emploi du temps publié (E53)** — uniquement les séances `publie` de sa classe ; changement de classe suivi par `parcours41`, sans.recopie des droits d'un autre site.
3. **Direction · Planning (DIR53)** — crée une séance ; le serveur renvoie la liste des conflits bloquants sans jamais déplacer automatiquement : chevauchement enseignant, salle, classe ; salle inexistante ou trop petite ; jour fermé ; semaine A/B incompatible.
4. **Direction · publication** — `publier` incrémente une version de publication journalisée (`edu_org51.publications`) et rend les séances visibles aux familles ; `annuler` et `exception` (déplacer/annuler/remplacer à une date) restent tracés.
5. **Deux sites** — `direction.agdal` ne lit ni ne modifie les séances de `sale` ; `auth.uid()` et `site` bornent chaque requête.

## Limites

- Migration **écrite, non appliquée** au DEV partagé ; navigateur et comptes Auth **NON TESTÉS**.
- Import Excel, PDF classe/enseignant/salle, semaine A/B complète avec récurrence et exports calendrier individuel : non livrés dans cette tranche.
