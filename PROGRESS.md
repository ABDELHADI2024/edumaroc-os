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


## V4.5 · Documents et archivage intelligent

- Spécification fonctionnelle et de sécurité : V4.5-DOCUMENTS.md.
- Interface web autonome : V4.5-documents.html. Elle utilise Supabase Auth, les tables documentaires et le bucket privé.
- Base de données edumaroc-dev : tables edu_doc_memberships, edu_doc_student_links, edu_doc_categories, edu_documents, edu_document_versions et edu_document_events créées avec RLS.
- Bucket privé edu-documents créé, PDF/JPEG/PNG, 15 Mo maximum.
- Politiques Storage et RLS ajoutées ; les comptes doivent encore recevoir leurs appartenances école/rôle et liens parent-élève/enseignant-élève.
- Publication, archivage et restauration disponibles dans l'interface ; dépôt et lecture via Storage privé.
- Non terminé pour production : intégration dans les routes générées P24/E32, tests de bout en bout avec plusieurs comptes Auth, gestion avancée des versions, OCR/IA et validation des règles de conservation.
- Ne pas utiliser de données scolaires réelles avant onboarding des comptes et tests d'isolation.

## V4.7 · Doublons et fusion des dossiers

- Interface web autonome : V4.7-doublons.html.
- Design et UI strictement alignés sur V4.5-documents.html (palette navy/green, panneaux, tableaux, pills, boutons).
- Simulation locale avec données fictives de dossiers élèves.
- Détection de doublons par similarité de nom + date de naissance + établissement (score).
- Comparaison côte à côte et fusion contrôlée (marquage du dossier fusionné).
- Compteurs en temps réel (dossiers actifs, doublons potentiels, fusions réalisées).
- Prochaine étape possible : brancher sur les vraies tables Supabase et journaliser les fusions.
