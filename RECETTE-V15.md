# V15 · Validation générale et préparation de production · Recette

## Scénarios à rejouer (sur copie fictive ou anonymisée autorisée)

- École indépendante et groupe multisite
- Fratrie, divorce, tuteur, payeur distinct
- Changement de responsable, mandat retiré, enseignant multisite, dossier transféré
- Vérifier le cloisonnement de chaque page, API, fichier, recherche, export, compteur, notification, tâche de fond
- Contrôler les anciens chemins d'accès

## Matrice des droits effectifs

Voir `V15-matrice-droits.md`. Refus par défaut, aucune auto-élévation, séparation client/site stricte.

## Recette de migration

- Import Excel, reprise des années, soldes de départ, rapprochements d'effectifs, modèles Massar disponibles, exports
- Mesurer durée, erreurs, doublons et pertes
- Tester sauvegarde, restauration vérifiée, retour à la version précédente, compatibilité des clients mobiles plus anciens

## Performance

- Définir avec le propriétaire les volumes et objectifs mesurables
- Mesurer sur environnement de test dédié (temps de réponse, concurrence, publications, bulletins, facturations)
- Jamais de charge sur la production

## Accessibilité et compatibilité

- Traductions, RTL, navigation, navigateurs, appareils physiques, impression, PDF, fuseau
- Guides super admin, responsable, secrétariat, enseignant, parent et élève

## Dossier de décision

Voir `V15-dossier-decision.md`. Verdict : BLOQUÉ (pas de mise en production sans preuves et revue indépendante).
