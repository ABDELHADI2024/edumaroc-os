# Élève • 40 parcours
Le dossier 0 correspond à Lina, le dossier 1 à Adam. Le numéro est un identifiant de démonstration. Les écrans sont accessibles depuis Plus.

## E01 · Mon profil

**Chemin** `#/eleve/{dossier}/profil` · Compte

- Données affichées ou attendues — Identité, classe, année et matricule.
- Action principale — Consulter la fiche.
- Service à développer en amont — Administration.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E02 · Carte scolaire

**Chemin** `#/eleve/{dossier}/carte` · Compte

- Données affichées ou attendues — Matricule, établissement et validité.
- Action principale — Afficher la carte de démonstration.
- Service à développer en amont — Administration.
- Vérification — Carte visuelle sans QR actif ni fonction de contrôle.

## E03 · Emploi du temps

**Chemin** `#/eleve/{dossier}/emploi-du-temps` · Planning

- Données affichées ou attendues — Jour, heure, salle et enseignant.
- Action principale — Choisir le jour.
- Service à développer en amont — Planification.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E04 · Calendrier

**Chemin** `#/eleve/{dossier}/calendrier` · Planning

- Données affichées ou attendues — Date, titre et lieu.
- Action principale — Ajouter au calendrier.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E05 · Mes matières

**Chemin** `#/eleve/{dossier}/matieres` · Travail

- Données affichées ou attendues — Discipline et enseignant.
- Action principale — Ouvrir le cours.
- Service à développer en amont — Direction pédagogique.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E06 · Mes cours

**Chemin** `#/eleve/{dossier}/cours` · Travail

- Données affichées ou attendues — Matière, chapitre et support.
- Action principale — Enregistrer le support.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E07 · Cahier de textes

**Chemin** `#/eleve/{dossier}/cahier` · Travail

- Données affichées ou attendues — Objectif, contenu et devoir.
- Action principale — Voir le devoir.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E08 · Mes devoirs

**Chemin** `#/eleve/{dossier}/devoirs` · Travail

- Données affichées ou attendues — Travail, consigne et date limite.
- Action principale — Marquer terminé.
- Service à développer en amont — Enseignant.
- Vérification — Le parent lit le statut. L’élève marque le travail terminé ou le dépose. La remise rend le travail visible aux deux profils. Une remise de remplacement écrase la précédente dans la démo.

## E09 · Remise des travaux

**Chemin** `#/eleve/{dossier}/remise` · Travail

- Données affichées ou attendues — Devoir, réponse, fichier et statut.
- Action principale — Déposer un travail.
- Service à développer en amont — Enseignant.
- Vérification — Sélectionner un devoir, fournir un texte ou un fichier. Un envoi vide doit échouer. Vérifier la mise à jour des deux accueils.

## E10 · Corrections

**Chemin** `#/eleve/{dossier}/corrections` · Travail

- Données affichées ou attendues — Solution et explication.
- Action principale — Revoir la méthode.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E11 · Exercices

**Chemin** `#/eleve/{dossier}/exercices` · Travail

- Données affichées ou attendues — Énoncé, réponse et correction.
- Action principale — Vérifier ma réponse.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E12 · Quiz

**Chemin** `#/eleve/{dossier}/quiz` · Travail

- Données affichées ou attendues — Question, choix, score et explication.
- Action principale — Répondre.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E13 · Examens

**Chemin** `#/eleve/{dossier}/examens` · Planning

- Données affichées ou attendues — Date, salle, durée et consignes.
- Action principale — Ajouter au calendrier.
- Service à développer en amont — Responsable examens.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E14 · Mes notes

**Chemin** `#/eleve/{dossier}/notes` · Résultats

- Données affichées ou attendues — Matière, contrôle et note publiée.
- Action principale — Filtrer par matière.
- Service à développer en amont — Enseignant.
- Vérification — Les filtres changent de matière. Les exemples sont supposés publiés. Le futur serveur doit exclure les brouillons et les notes uniquement validées.

## E15 · Mes moyennes

**Chemin** `#/eleve/{dossier}/moyennes` · Résultats

- Données affichées ou attendues — Moyennes et coefficients.
- Action principale — Voir le calcul.
- Service à développer en amont — Direction pédagogique.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E16 · Mes bulletins

**Chemin** `#/eleve/{dossier}/bulletins` · Résultats

- Données affichées ou attendues — Période et résultats publiés.
- Action principale — Imprimer ou enregistrer en PDF.
- Service à développer en amont — Conseil de classe.
- Vérification — Le bulletin peut être imprimé depuis le navigateur. Les trois matières ont le même poids. La version signée et les archives restent à produire.

## E17 · Ma progression

**Chemin** `#/eleve/{dossier}/progression` · Résultats

- Données affichées ou attendues — Comparaison des contrôles.
- Action principale — Comparer les résultats.
- Service à développer en amont — Direction pédagogique.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E18 · Mes compétences

**Chemin** `#/eleve/{dossier}/competences` · Résultats

- Données affichées ou attendues — Compétence, niveau et conseil.
- Action principale — Lire les conseils.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E19 · Mes objectifs

**Chemin** `#/eleve/{dossier}/objectifs` · Travail

- Données affichées ou attendues — Objectif et état.
- Action principale — Ajouter et cocher.
- Service à développer en amont — Élève.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E20 · Mes absences

**Chemin** `#/eleve/{dossier}/absences` · Planning

- Données affichées ou attendues — Séance et statut du justificatif.
- Action principale — Suivre la justification.
- Service à développer en amont — Vie scolaire.
- Vérification — A01 ouvre le détail. Le parent saisit le motif et le texte puis joint éventuellement un PDF ou une photo. Un dépôt reste modifiable en attente. Vérifier côté élève la lecture seule. La vie scolaire contrôle le dépôt et peut demander un complément, le refuser ou l’accepter.

## E21 · Mes retards

**Chemin** `#/eleve/{dossier}/retards` · Planning

- Données affichées ou attendues — Heure, durée et statut.
- Action principale — Consulter.
- Service à développer en amont — Vie scolaire.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E22 · Comportement

**Chemin** `#/eleve/{dossier}/comportement` · Résultats

- Données affichées ou attendues — Observation et encouragement.
- Action principale — Lire le détail.
- Service à développer en amont — Vie scolaire.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E23 · Messagerie

**Chemin** `#/eleve/{dossier}/messages` · Échanges

- Données affichées ou attendues — Destinataire et texte.
- Action principale — Poser une question.
- Service à développer en amont — Enseignant.
- Vérification — Choisir le service, écrire un texte non vide, vérifier le fil du profil et du dossier. La livraison au destinataire reste à connecter.

## E24 · Annonces

**Chemin** `#/eleve/{dossier}/annonces` · Échanges

- Données affichées ou attendues — Message et date.
- Action principale — Lire l’annonce.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E25 · Notifications

**Chemin** `#/eleve/{dossier}/notifications` · Échanges

- Données affichées ou attendues — Alerte et état.
- Action principale — Marquer comme lu.
- Service à développer en amont — Système.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E26 · Bibliothèque

**Chemin** `#/eleve/{dossier}/bibliotheque` · Services

- Données affichées ou attendues — Prêt et retour.
- Action principale — Demander une prolongation.
- Service à développer en amont — Bibliothécaire.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E27 · Ressources

**Chemin** `#/eleve/{dossier}/ressources` · Travail

- Données affichées ou attendues — Fiche et contenu.
- Action principale — Sauvegarder.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E28 · Transport

**Chemin** `#/eleve/{dossier}/transport` · Services

- Données affichées ou attendues — Circuit et horaires.
- Action principale — Consulter.
- Service à développer en amont — Transport.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E29 · Cantine

**Chemin** `#/eleve/{dossier}/cantine` · Services

- Données affichées ou attendues — Menu et réservation familiale.
- Action principale — Voir le menu.
- Service à développer en amont — Restauration.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E30 · Clubs

**Chemin** `#/eleve/{dossier}/clubs` · Services

- Données affichées ou attendues — Activité et participation.
- Action principale — S’inscrire.
- Service à développer en amont — Animation.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E31 · Événements

**Chemin** `#/eleve/{dossier}/evenements` · Planning

- Données affichées ou attendues — Événement et inscription.
- Action principale — Participer.
- Service à développer en amont — Animation.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E32 · Documents

**Chemin** `#/eleve/{dossier}/documents` · Services

- Données affichées ou attendues — Document personnel.
- Action principale — Imprimer.
- Service à développer en amont — Secrétariat.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E33 · Demandes

**Chemin** `#/eleve/{dossier}/demandes` · Services

- Données affichées ou attendues — Objet, motif et suivi.
- Action principale — Faire une demande.
- Service à développer en amont — Secrétariat.
- Vérification — Choisir un type, renseigner un motif, vérifier la référence et retirer si besoin. Le traitement du secrétariat reste à créer.

## E34 · Orientation

**Chemin** `#/eleve/{dossier}/orientation` · Services

- Données affichées ou attendues — Centres d’intérêt et pistes.
- Action principale — Explorer un domaine.
- Service à développer en amont — Conseiller.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E35 · Aide pédagogique

**Chemin** `#/eleve/{dossier}/assistant` · Travail

- Données affichées ou attendues — Sujet et indice prédéfini.
- Action principale — Obtenir un indice local.
- Service à développer en amont — Enseignant.
- Vérification — Le contenu provient de fiches préparées. Aucun modèle IA connecté.

## E36 · Révisions

**Chemin** `#/eleve/{dossier}/revisions` · Travail

- Données affichées ou attendues — Matière et tâche.
- Action principale — Planifier une révision.
- Service à développer en amont — Élève.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E37 · Favoris

**Chemin** `#/eleve/{dossier}/favoris` · Compte

- Données affichées ou attendues — Supports sélectionnés.
- Action principale — Retirer un favori.
- Service à développer en amont — Élève.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E38 · Hors connexion

**Chemin** `#/eleve/{dossier}/hors-ligne` · Compte

- Données affichées ou attendues — Supports enregistrés.
- Action principale — Lire ou télécharger.
- Service à développer en amont — Élève.
- Vérification — Les contenus sont embarqués dans le HTML. Le navigateur conserve les références favorites localement.

## E39 · Aide et signalement

**Chemin** `#/eleve/{dossier}/aide` · Échanges

- Données affichées ou attendues — Sujet et description.
- Action principale — Signaler un problème.
- Service à développer en amont — Vie scolaire.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## E40 · Paramètres

**Chemin** `#/eleve/{dossier}/parametres` · Compte

- Données affichées ou attendues — Affichage et alertes.
- Action principale — Configurer.
- Service à développer en amont — Utilisateur.
- Vérification — Le français est la seule langue disponible. Les préférences de taille et de compteur sont locales. Une réinitialisation concerne les deux profils du dossier.