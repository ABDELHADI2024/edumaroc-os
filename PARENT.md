# Parent • 40 parcours
Le dossier 0 correspond à Lina, le dossier 1 à Adam. Le numéro est un identifiant de démonstration. Les écrans sont accessibles depuis Plus.

## P01 · Mes enfants

**Chemin** `#/parent/{dossier}/enfants` · Scolarité

- Données affichées ou attendues — Identité, classe, école et année.
- Action principale — Changer de dossier.
- Service à développer en amont — Administration.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P02 · Emploi du temps

**Chemin** `#/parent/{dossier}/emploi-du-temps` · Scolarité

- Données affichées ou attendues — Jour, heure, salle, enseignant et matière.
- Action principale — Choisir le jour.
- Service à développer en amont — Planification.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P03 · Calendrier

**Chemin** `#/parent/{dossier}/calendrier` · Scolarité

- Données affichées ou attendues — Date, événement et lieu.
- Action principale — Ajouter au calendrier.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P04 · Absences et retards

**Chemin** `#/parent/{dossier}/absences` · Scolarité

- Données affichées ou attendues — Date, créneau, appel, motif, justificatif et décision.
- Action principale — Justifier.
- Service à développer en amont — Vie scolaire.
- Vérification — A01 ouvre le détail. Le parent saisit le motif et le texte puis joint éventuellement un PDF ou une photo. Un dépôt reste modifiable en attente. Vérifier côté élève la lecture seule. La vie scolaire contrôle le dépôt et peut demander un complément, le refuser ou l’accepter.

## P05 · Notes

**Chemin** `#/parent/{dossier}/notes` · Scolarité

- Données affichées ou attendues — Matière, contrôle, date, note et commentaire.
- Action principale — Filtrer par matière.
- Service à développer en amont — Enseignant.
- Vérification — Les filtres changent de matière. Les exemples sont supposés publiés. Le futur serveur doit exclure les brouillons et les notes uniquement validées.

## P06 · Moyennes

**Chemin** `#/parent/{dossier}/moyennes` · Scolarité

- Données affichées ou attendues — Moyenne et poids par matière.
- Action principale — Voir le calcul.
- Service à développer en amont — Direction pédagogique.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P07 · Bulletins

**Chemin** `#/parent/{dossier}/bulletins` · Scolarité

- Données affichées ou attendues — Période, résultats et appréciation publiée.
- Action principale — Imprimer ou enregistrer en PDF.
- Service à développer en amont — Conseil de classe.
- Vérification — Le bulletin peut être imprimé depuis le navigateur. Les trois matières ont le même poids. La version signée et les archives restent à produire.

## P08 · Devoirs

**Chemin** `#/parent/{dossier}/devoirs` · Scolarité

- Données affichées ou attendues — Énoncé, échéance et état du travail.
- Action principale — Suivre la remise.
- Service à développer en amont — Enseignant.
- Vérification — Le parent lit le statut. L’élève marque le travail terminé ou le dépose. La remise rend le travail visible aux deux profils. Une remise de remplacement écrase la précédente dans la démo.

## P09 · Cahier de textes

**Chemin** `#/parent/{dossier}/cahier` · Scolarité

- Données affichées ou attendues — Séance, contenu, objectif et suite.
- Action principale — Voir le travail associé.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P10 · Examens

**Chemin** `#/parent/{dossier}/examens` · Scolarité

- Données affichées ou attendues — Date, durée, lieu et consignes.
- Action principale — Ajouter un rappel calendrier.
- Service à développer en amont — Responsable examens.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P11 · Compétences

**Chemin** `#/parent/{dossier}/competences` · Scolarité

- Données affichées ou attendues — Compétence, niveau et conseil.
- Action principale — Lire les conseils.
- Service à développer en amont — Enseignant.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P12 · Comportement

**Chemin** `#/parent/{dossier}/comportement` · Scolarité

- Données affichées ou attendues — Date, observation et mesure.
- Action principale — Lire le détail.
- Service à développer en amont — Vie scolaire.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P13 · Suivi pédagogique

**Chemin** `#/parent/{dossier}/suivi` · Scolarité

- Données affichées ou attendues — Observation et action recommandée.
- Action principale — Prendre rendez-vous.
- Service à développer en amont — Professeur principal.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P14 · Factures

**Chemin** `#/parent/{dossier}/factures` · Finance

- Données affichées ou attendues — Numéro, objet, échéance, montant et solde.
- Action principale — Consulter la facture.
- Service à développer en amont — Facturation.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P15 · Paiements

**Chemin** `#/parent/{dossier}/paiements` · Finance

- Données affichées ou attendues — Facture, montant et mode.
- Action principale — Simuler un versement.
- Service à développer en amont — Caisse.
- Vérification — Sélectionner une facture puis saisir un montant positif inférieur ou égal au solde. Un paiement partiel crée un reçu et réduit le solde. Aucune transaction bancaire.

## P16 · Reçus

**Chemin** `#/parent/{dossier}/recus` · Finance

- Données affichées ou attendues — Référence, date, montant et facture.
- Action principale — Imprimer un reçu.
- Service à développer en amont — Caisse.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P17 · Échéancier

**Chemin** `#/parent/{dossier}/echeancier` · Finance

- Données affichées ou attendues — Date, objet et solde par échéance.
- Action principale — Choisir une échéance.
- Service à développer en amont — Facturation.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P18 · Remises et bourses

**Chemin** `#/parent/{dossier}/bourses` · Finance

- Données affichées ou attendues — Avantage, base, montant et période.
- Action principale — Voir la facture liée.
- Service à développer en amont — Direction financière.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P19 · Messagerie

**Chemin** `#/parent/{dossier}/messages` · Messages

- Données affichées ou attendues — Service, texte, date et fil.
- Action principale — Écrire un message.
- Service à développer en amont — Secrétariat.
- Vérification — Choisir le service, écrire un texte non vide, vérifier le fil du profil et du dossier. La livraison au destinataire reste à connecter.

## P20 · Annonces

**Chemin** `#/parent/{dossier}/annonces` · Messages

- Données affichées ou attendues — Titre, date et contenu.
- Action principale — Lire l’annonce.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P21 · Notifications

**Chemin** `#/parent/{dossier}/notifications` · Messages

- Données affichées ou attendues — Événement, origine et lecture.
- Action principale — Marquer comme lu.
- Service à développer en amont — Système.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P22 · Rendez-vous

**Chemin** `#/parent/{dossier}/rendez-vous` · Messages

- Données affichées ou attendues — Interlocuteur, créneau et motif.
- Action principale — Demander un créneau.
- Service à développer en amont — Secrétariat.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P23 · Réunions

**Chemin** `#/parent/{dossier}/reunions` · Messages

- Données affichées ou attendues — Date, lieu et participation.
- Action principale — Confirmer la présence.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P24 · Documents

**Chemin** `#/parent/{dossier}/documents` · Services

- Données affichées ou attendues — Document, date et état.
- Action principale — Imprimer une attestation.
- Service à développer en amont — Secrétariat.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P25 · Demandes

**Chemin** `#/parent/{dossier}/demandes` · Services

- Données affichées ou attendues — Type, motif, date et statut.
- Action principale — Créer une demande.
- Service à développer en amont — Secrétariat.
- Vérification — Choisir un type, renseigner un motif, vérifier la référence et retirer si besoin. Le traitement du secrétariat reste à créer.

## P26 · Autorisations

**Chemin** `#/parent/{dossier}/autorisations` · Services

- Données affichées ou attendues — Sortie, lieu, coût et réponse.
- Action principale — Autoriser ou refuser.
- Service à développer en amont — Direction.
- Vérification — Vérifier la décision dans Événements côté élève. La réponse parentale reste réversible dans cette démonstration.

## P27 · Réclamations

**Chemin** `#/parent/{dossier}/reclamations` · Services

- Données affichées ou attendues — Objet, description et réponse.
- Action principale — Déposer une réclamation.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P28 · Réinscription

**Chemin** `#/parent/{dossier}/reinscription` · Services

- Données affichées ou attendues — Année cible et souhait.
- Action principale — Transmettre le souhait.
- Service à développer en amont — Admissions.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P29 · Transport scolaire

**Chemin** `#/parent/{dossier}/transport` · Services

- Données affichées ou attendues — Circuit, arrêt, horaires et contact.
- Action principale — Voir le trajet.
- Service à développer en amont — Transport.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P30 · Position du bus

**Chemin** `#/parent/{dossier}/trajet` · Services

- Données affichées ou attendues — Étapes et heure du dernier point fictif.
- Action principale — Consulter les étapes.
- Service à développer en amont — Transport.
- Vérification — Les étapes sont fictives. Aucun capteur GPS connecté.

## P31 · Cantine

**Chemin** `#/parent/{dossier}/cantine` · Services

- Données affichées ou attendues — Menu, jour et réservation.
- Action principale — Réserver un repas.
- Service à développer en amont — Restauration.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P32 · Santé

**Chemin** `#/parent/{dossier}/sante` · Services

- Données affichées ou attendues — Passage et consigne communicable.
- Action principale — Contacter l’infirmerie.
- Service à développer en amont — Infirmerie.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P33 · Bibliothèque

**Chemin** `#/parent/{dossier}/bibliotheque` · Services

- Données affichées ou attendues — Ouvrage, date de retour et état.
- Action principale — Demander une prolongation.
- Service à développer en amont — Bibliothécaire.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P34 · Activités

**Chemin** `#/parent/{dossier}/activites` · Services

- Données affichées ou attendues — Club, date et inscription.
- Action principale — Inscrire ou retirer.
- Service à développer en amont — Animation.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P35 · Internat

**Chemin** `#/parent/{dossier}/internat` · Services

- Données affichées ou attendues — Unité, retour et sortie.
- Action principale — Demander une sortie.
- Service à développer en amont — Internat.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P36 · Galerie

**Chemin** `#/parent/{dossier}/galerie` · Services

- Données affichées ou attendues — Album et illustration autorisée.
- Action principale — Agrandir.
- Service à développer en amont — Communication.
- Vérification — Une seule illustration originale de démonstration. Aucune photo réelle.

## P37 · Sondages

**Chemin** `#/parent/{dossier}/sondages` · Messages

- Données affichées ou attendues — Question et choix.
- Action principale — Répondre.
- Service à développer en amont — Direction.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P38 · Contacts utiles

**Chemin** `#/parent/{dossier}/contacts` · Messages

- Données affichées ou attendues — Service et disponibilité.
- Action principale — Contacter un service.
- Service à développer en amont — Administration.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P39 · Profil familial

**Chemin** `#/parent/{dossier}/famille` · Compte

- Données affichées ou attendues — Responsable, téléphone et courriel.
- Action principale — Modifier les coordonnées.
- Service à développer en amont — Administration.
- Vérification — Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.

## P40 · Paramètres

**Chemin** `#/parent/{dossier}/parametres` · Compte

- Données affichées ou attendues — Préférences d’affichage et alertes.
- Action principale — Configurer.
- Service à développer en amont — Utilisateur.
- Vérification — Le français est la seule langue disponible. Les préférences de taille et de compteur sont locales. Une réinitialisation concerne les deux profils du dossier.