# V5.1 · Point de reprise · Référentiels d'organisation scolaire

## État

- **Version** : V5.1 (première tranche de V5)
- **Mode** : série
- **Base** : `opencode/v4-8-coherence` @ `845a481` (non fusionnée)
- **Branche** : `opencode/v5-1-referentiels`
- **Chaîne des bases** : `develop` (504afa8) ← `opencode/v4-8-coherence` ← `opencode/v5-1-referentiels`
- **Tranche terminée** : V5.1 · référentiels d'organisation, calendriers, classes/places source unique, listes administrables
- **Tranches restantes** : V5.2 affectations ; V5.3 planning manuel ; V5.4 conflits et propositions ; V5.5 publication et mobile

## Fichiers

- `supabase/migrations/202701010016_organisation_v51.sql` (**écrite, NON appliquée**)
- `organisation51.js` : module Direction « Organisation scolaire »
- `connected.js` : onglet Direction, accueil, soumission `org51`, rafraîchissement et suspension du polling
- `build_connected.py` : intégration de `organisation51.js` dans `EduMaroc-Connecte.html`
- `build.py` + 4 catalogs : route `DIR51`
- `tests.cjs` : contrôles V5.1
- `RECETTE-V51.md`, `docs/livraisons/V5.1/REPRISE.md`

## Tests

| Commande | Résultat réel |
|---|---|
| `python build.py` | **RÉUSSI** |
| `python build_connected.py` | **RÉUSSI** |
| `node tests.cjs` | **RÉUSSI** (160 pages + V4.8 + V5.1) |
| `node tests/connected.cjs` | **RÉUSSI** (HTML connecté, 5 profils simulés) |
| Migration V5.1 sur base isolée | **NON TESTÉ** |
| Navigateur DIR48/DIR51 sur edumaroc-dev | **NON TESTÉ** |

## Problèmes ouverts

- **Majeur** : exécution SQL et recette navigateur non réalisées (accès dashboard Supabase absent).
- **Mineur** : l'archivage ne propose pas encore de restauration dédiée (désactivation disponible) ; les affects et conflits V5.2+ ne sont pas commencés.

## Prochaines actions

1. Appliquer `202701010016_organisation_v51.sql` sur une base de test isolée.
2. Contrôler `edu_organisation('lire')` avec `direction.agdal`, puis refus intersites depuis `direction.sale`.
3. Vérifier `places` = comptage `cycle32` et blocage d'un doublon `(site,liste,code)`.
4. Ouvrir `opencode/v5-2-affectations` depuis cette branche pour les affectations année/site/niveau/classe/matière/enseignant.

## Commande de reprise

```powershell
git checkout opencode/v5-1-referentiels
python build.py
python build_connected.py
node tests.cjs
node tests/connected.cjs
```
