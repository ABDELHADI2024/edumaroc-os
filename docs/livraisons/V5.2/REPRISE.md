# V5.2 · Point de reprise · Affectations

## État

- **Version** : V5.2
- **Mode** : série
- **Base** : `opencode/v5-1-referentiels` @ `b1cb10e`
- **Branche** : `opencode/v5-2-affectations`
- **Chaîne des bases** : `develop` (504afa8) ← `opencode/v4-8-coherence` ← `opencode/v5-1-referentiels` ← `opencode/v5-2-affectations`
- **Tranche terminée** : affectations direction, contrôle référentiel et site, modification versionnée et archivage
- **Tranches restantes** : V5.3 planning manuel ; V5.4 moteur de conflits et propositions ; V5.5 publication et mobile

## Fichiers

- `supabase/migrations/202701010017_affectations_v52.sql` (**écrite, NON appliquée**)
- `organisation51.js` : `page52`, `draw52`, onglet Affectations
- `connected.js` : vue `affectations`, soumission `org51`, rafraîchissement
- `build.py` + 4 catalogs : `DIR52`
- `tests.cjs` : contrôles V5.2
- `RECETTE-V52.md`, `docs/livraisons/V5.2/REPRISE.md`

## Tests

| Commande | Résultat réel |
|---|---|
| `python build.py` / `python build_connected.py` | **RÉUSSI** |
| `node tests.cjs` / `node tests/connected.cjs` | **RÉUSSI** |
| Migration V5.2 sur base isolée | **NON TESTÉ** |
| Navigateur DIR52 sur edumaroc-dev | **NON TESTÉ** |

## Prochaines actions

1. Appliquer les migrations V4.8, V5.1, V5.2 dans l'ordre sur une base de test isolée.
2. Rejouer les refus intersites et de référentiel via `edu_affectations`.
3. Ouvrir `opencode/v5-3-planning` pour le planning hebdomadaire et quotidien.

## Commande de reprise

```powershell
git checkout opencode/v5-2-affectations
python build.py
python build_connected.py
node tests.cjs
node tests/connected.cjs
```
