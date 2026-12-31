# V2.1 • Recette du 31 décembre 2026

## Base de développement

Le projet edumaroc-dev contient deux clients, trois sites et dix profils liés à Supabase Auth. Agdal et Salé possèdent chacun une classe fictive, trois élèves et cinq profils. Le troisième site reste vide. Les comptes sont réservés à la démonstration. Les identifiants individuels ne sont pas dans Git.

## Test effectué via Auth et l’API Supabase

Les dix connexions par e-mail et mot de passe ont réussi. Le rôle et le site ont été contrôlés sur les dix retours. Chaque parent et élève reçoit un seul élève lié. Les autres profils voient trois élèves.

| Étape | Résultat |
|---|---|
| Appel de 10 h le 4 janvier 2027, Agdal | Une absence et deux présences |
| Lecture parent avant contrôle | Absence invisible |
| Confirmation vie scolaire | État à justifier pour le parent |
| Justificatif texte | Texte restitué à la vie scolaire |
| Acceptation | Dossier 1 accepté, confirmé en base |
| Enseignant, élève et direction | Champs justification et réponse absents du retour |
| Comparaison du deuxième site | Les cinq réponses de Salé sont restées identiques |

Le test écrit une séance fictive. Pour le rejouer sur ce projet de développement uniquement, exécuter python tests/online.py avec en argument le chemin du fichier JSON privé contenant les dix paires e-mail et mot de passe. Utiliser un fichier hors du dépôt. Le test choisit une séance disponible.

## Contrôles locaux

Les tests Node de la V2 passent. Le test tests/connected.cjs vérifie le rendu JavaScript du formulaire et des cinq profils en simulant les données du serveur. La V2.1 n’a pas fait l’objet d’une recette Chrome interactive. Le précédent Rapport-Chrome.html concerne la V2 locale.

## Points ouverts avant production

Les tables privées interdisent l’accès direct. La fonction publique edu_assiduite exécute les contrôles de rattachement et de rôle avec des droits élevés. L’analyseur Supabase signale cette fonction accessible aux utilisateurs authentifiés, la protection des mots de passe compromis désactivée et huit tables sous RLS sans politiques directes. Conserver une revue indépendante avant usage réel. Les contrôles ci-dessus ne prouvent pas une isolation complète. Le prototype suppose une classe par site et une affectation par utilisateur. La session reste en mémoire jusqu’à sa fermeture ou l’expiration du jeton. Le serveur ne reçoit aucune pièce jointe. L’actualisation est manuelle. Prévoir gestion des comptes, renouvellement de session, stockage privé des pièces et notifications avant pilote réel.
