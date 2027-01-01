# V5.1 · Référentiels d'organisation scolaire · Recette

## Parcours Parent et Élève (point de départ : téléphone)

1. **Parent · Mes enfants** — « Emploi du temps » affiche les cours publiés par la direction ; aucun référentiel d'organisation n'est exposé au parent (aucune salle ou capacité interne, aucun planning d'une autre école).
2. **Élève · Emploi du temps** — consulte uniquement ses cours, horaires, salles et professeur. Le module `DIR51` n'est accessible à aucun profil parent/élève.
3. **Direction · Organisation scolaire** — depuis Accueil, ouvre « Organisation ». Vue : calendriers, classes avec places issues de `cycle32`, listes administrables (périodes, cycles, niveaux, filières, options, bâtiments, salles, matières, créneaux, jours fériés, groupes, sous-groupes) et historique.
4. **Direction · ajout** — saisit code, libellé, ordre, motif. Un doublon `(site,liste,code)` est refusé par contrainte d'unicité ; mot de passe ou secret jamais demandé.
5. **Direction · renommage / ordre / archivage** — chaque action exige un motif (1–300 caractères) et journalise acteur, liste, référence, action, motif. L'archivage est réversible par désactivation, aucune suppression physique : l'historique des inscriptions reste intact.
6. **Direction · calendriers multiples** — crée un calendrier par année et fuseau (`Africa/Casablanca` par défaut), active/désactive les jours ouvrés de 1 à 7. Les dates locales et instants UTC restent distincts.
7. **Deux sites d'un groupe** — `direction.agdal` ne lit et ne modifie que les référentiels de `agdal` ; toute tentative sur `sale` est refusée par `auth.uid()` + `fonction='direction'`.
8. **Classes pleines** — le décompte `places` provient de `cycle32` (`sortie is null`) comparé à `classes32.capacite`. Aucun second compteur n'est créé : l'admission et l'organisation ne peuvent pas diverger.

## Matrice rôle × action × ressource × état

| Rôle | Action | Ressource | État | Contrôle |
|---|---|---|---|---|
| direction | lecture | calendriers, référentiels, classes du site | actif | `edu_organisation('lire')` |
| direction | ajouter / renommer / ordonner / archiver | `edu_org51.referentiels` du site | non archivé | `auth.uid()` + `fonction='direction'` + motif |
| direction | créer calendrier / jours ouvrés | `edu_org51.calendriers` du site | actif | idem |
| parent | aucune | — | — | route `DIR51` absente du catalogue parent |
| eleve | aucune | — | — | route `DIR51` absente du catalogue élève |

## Limites

- Migration `20270101210016_organisation_v51.sql` **écrite, non appliquée** au DEV partagé : aucune preuve SQL réelle.
- Scénarios navigateur et isolation intersites **NON TESTÉS** sans accès aux comptes Auth de test.
- Affectations, planning manuel, moteur de conflits, publication versionnée et mobile : tranches V5.2 à V5.5.
