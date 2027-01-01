# V4.8 · Intégrité et cohérence · Recette et parcours

## Parcours Parent et Élève (point de départ : téléphone)

1. **Parent · Mes enfants** — ouvre « Documents de mes enfants » (P24). L'écran ne montre que les documents publiés pour les enfants couverts par un mandat actif (`'documents'=any(liens42.droits)` et `edu_demo.actif42`). Le choix d'enfant n'est pas libre : la liste `enfants` provient de `edu_dossiers` filtré par `acces45`.
2. **Parent · révocation** — la direction suspend le lien familial. À la prochaine ouverture, le document disparaît sans délai, sans message SQL, sans résidu dans le cache affiché. Le téléchargement direct par l'ancien chemin Storage est refusé par `lecture45` / `edu_demo.objet45`.
3. **Élève · Mes documents** (E32) — voit uniquement ses propres documents, jamais ceux de la fratrie ni les pièces `restricted` ou `medical`. Le libellé « Documents de mes enfants » n'apparaît pas.
4. **Élève · changement de droits** — si le compte élève est rattaché à deux identités incompatibles, l'audit signale l'ambiguïté ; aucune correction automatique n'est appliquée, une validation humaine est requise.
5. **Parent · deux sites d'un groupe** — un parent ayant un enfant à Agdal et un autre à Hay Riad ne voit pas les documents d'un site pour lequel son mandat est suspendu, même si le compte Auth est le même.
6. **Direction · Qualité des données** (DIR48) — depuis Accueil, ouvre « Qualité des données ». Vue générale : compteurs par catégorie sur le site de la direction uniquement. Boutons : « Voir le détail » (choix d'enfant), « Révoquer le mandat », « Réactiver le mandat ». Analyse en lecture seule par défaut ; toute révocation demande une confirmation et un motif de 1 à 300 caractères.
7. **Direction · prévisualisation des conséquences** — avant correction, l'écran de détail affiche le compte Parent lié, la liste des mandats avec droits et échéance, et les documents de l'enfant. Aucune correction déterministe n'est encore exécutée dans cette tranche.
8. **Surveillance · comparaison en lecture** (VS47) — conserve uniquement la lecture des doublons ; aucun bouton de révocation n'est rendu (`admin=false`).
9. **Super Admin** — aucun accès métier automatique ; les indicateurs techniques restent hors de cette tranche.

## Écran `DIR48 · Qualité des données`

| Élément | Détail |
|---|---|
| Chemin | Accueil → Qualite des donnees (route `DIR48`, handler `dossiers47.js`, mode `audit`) |
| Rôle | `direction` uniquement (contrôle serveur `edu_audit48.*`, `auth.uid()` + `fonction='direction'`) |
| Filtres | Site du demandeur (implicite et non contournable), enfant pour le détail |
| Vue générale | Comptes Auth sans profil, profils sans compte Auth, e-mails non confirmés, documents orphelins, sans version, brouillons exposés, documents d'enfants archivés |
| Boutons | Voir le détail, Révoquer le mandat, Réactiver le mandat |
| Préconditions | Mandat non suspendu pour révoquer ; suspendu et non expiré pour réactiver |
| Confirmation | `confirm()` + motif obligatoire (`reason48`) |
| Résultat | Détail actualisé, notification en français, ligne journalisée dans `edu_demo.actions42` |
| Retour / annulation | Bouton Actualiser de l'en-tête ; réactivation réversible si non expiré |
| États | Chargement (`run()` verrouille les boutons), aucune anomalie, refus serveur, session expirée (`send()` déclenche `login()`), double clic bloqué par `locked` |

## Matrice rôle × action × ressource × état

| Rôle | Action | Ressource | État | Serveur |
|---|---|---|---|---|
| direction | lecture vue générale | profils, mandats, documents du site | actif | `edu_audit48.audit_auth_profils`, `audit_documents` |
| direction | lecture détail | une `identites41` du site | actif ou archivé | `edu_audit48.detail_enfant` |
| direction | révoquer | `liens42` du site | non suspendu | `edu_audit48.revoquer_mandat_enfant` |
| direction | réactiver | `liens42` du site | suspendu, non expiré | `edu_audit48.reactiver_mandat_enfant` |
| parent | lecture documents | `edu_documents` d'un enfant lié | mandat actif, publication vérifiée | `edu_dossiers('docs','lire')` |
| eleve | lecture documents | `edu_documents` de sa fiche | mandat actif, publication vérifiée | `edu_dossiers('docs','lire')` |
| surveillance | comparaison | `unions47` du site | lecture seule | `edu_dossiers('fusion','lire')` |

## Limites de la tranche 1

- Les fonctions SQL sont **écrites mais non exécutées** sur `edumaroc-dev` (pas d'accès dashboard dans cet environnement).
- Le recours aux comptes Auth de test et au navigateur reste **NON TESTÉ**.
- Les catégories d'anomalies V4.5, V4.6, V4.7, les invariants inscriptions/classes/places/soldes et les règles versionnées relèvent des tranches suivantes.
