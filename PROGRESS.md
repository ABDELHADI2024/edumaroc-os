# État de Mobile V2

## Disponible

- HTML autonome, deux profils et deux dossiers fictifs. Atlas et Al Manar illustrent deux identités graphiques. Lundi 4 janvier 2027 à 10 h 15 est une date de scénario fixe.
- 40 destinations par profil, navigation basse, recherche sous Plus, routes par dossier, formulaires, historique local des opérations principales.
- Le navigateur essaie d’enregistrer les données sous eduFamilyV2. L’emplacement du fichier, le navigateur, la navigation privée et le quota peuvent limiter la persistance. Un PDF ou une image ne doit pas dépasser 300 Ko. Les choix ne passent pas d’un appareil à l’autre.
- Les changements entre Parent et Élève sont une commande de démonstration. Ne saisir aucune information réelle. Les préférences sont propres au profil et au dossier. Paramètres permet de réinitialiser les deux profils de l’enfant actif.

## Limites

Données fictives, sans connexion au serveur de l’école. Aucune authentification ni autorisation réelle. Aucun paiement, GPS, envoi de message, signature, push, QR de contrôle, traitement par l’école ou appel IA réel. Les fiches de cours et les indices sont intégrés. Les documents sont des exemples imprimables. La galerie contient une illustration. Les notes sont considérées publiées et à poids égaux. Les langues autres que le français et la biométrie restent à faire. Il ne s’agit pas d’une application native.

## Circuit V2 réalisé

Appel et brouillon, transmission, contrôle, justification, nouvelle version, refus, demande de complément, acceptation, correction, annulation et bilan. Voir CIRCUIT-ABSENCES.md. Les trois nouveaux espaces couvrent uniquement l’assiduité. Les profils sont librement accessibles dans la simulation. Les fichiers V1 ne sont pas modifiés et leurs données ne sont pas reprises automatiquement.

## Prochaine étape

P08 et P09 vers E06 à E10. Relier publication du devoir par l’enseignant, remise par l’élève, correction et visibilité du retour au parent.


## V4.6 — Transferts approfondis (en cours)

- Spécification initiale publiée dans `V4.6-TRANSFERTS.md`.
- Module de règles métier pures ajouté dans `transferts46.js` ; tests unitaires dédiés ajoutés et intégrés à la recette CI.
- Tests unitaires locaux du module : OK.
- Première interface V4.6 ajoutée au catalogue Parent > Services, avec formulaire de préparation et suivi local, en reprenant les composants, couleurs, cartes et navigation du design system existant.
- La génération HTML (`build.py`) et les tests de parcours ont été étendus pour inclure la nouvelle route.
- Cette interface reste une démonstration locale : elle ne transmet pas la demande à l'établissement et ne constitue pas un transfert réel.
- Non réalisé à ce stade : interface de traitement direction/établissement, migration/RPC Supabase, policies RLS, authentification et recette multi-établissements. Le module JS ne constitue pas une sécurité serveur.
- Aucun changement appliqué à Supabase DEV.
