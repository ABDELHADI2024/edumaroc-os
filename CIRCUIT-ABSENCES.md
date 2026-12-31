# Assiduité V2 • Du premier appel au bilan

## Démonstration en cinq rôles

Ouvrir EduMaroc-Assiduite.html. Depuis l’accueil, développer « Tester le circuit des absences ». L’application utilise deux dossiers fictifs. Pour l’essai, conserver Lina et la classe 2AC A. La séance de 8 h est déjà renseignée. Commencer par celle de 10 h. Les fichiers et actions restent sur le navigateur.

| Profil | Chemin | Essai |
|---|---|---|
| Enseignant | #/enseignant/0/appel | Cliquer sur Tous présents puis marquer Lina absente et enregistrer la transmission |
| Vie scolaire | #/surveillance/0/controle | Confirmer le signalement de 10 h pour informer la famille |
| Parent | #/parent/0/absences | Ouvrir la séance puis justifier avec un motif et une explication |
| Vie scolaire | #/surveillance/0/controle | Examiner la version, accepter ou demander un complément |
| Élève | #/eleve/0/absences | Lire la décision sans accéder au motif ou au fichier |
| Direction | #/direction/0/bilan | Filtrer les dates, contrôler les heures et exporter le CSV |

Remplacer 0 par 1 pour Adam. Le dossier actif détermine l’école et la classe de simulation. Deux camarades fictifs permettent un appel collectif. Seul le premier élève de chaque classe dispose de portails Parent et Élève. Utiliser Paramètres puis Réinitialiser ce dossier pour recommencer. Cette opération efface aussi les autres modifications locales du dossier.

## Écrans et règles

- ENS01 · Le brouillon autorise les lignes non renseignées. Une transmission exige un état pour chaque élève. Un retard exige une durée entière de 1 à 59 minutes. La séance d’une heure est identifiée par date et heure dans la classe active. Une deuxième transmission est rejetée. Préserver un brouillon avant de changer de séance.
- ENS02 · Après transmission, la feuille est verrouillée. L’enseignant peut signaler une erreur avec motif. La vie scolaire traite la demande et conserve l’historique. Une présence déclarée par erreur peut devenir une absence. Pour un signalement existant, le surveillant peut le maintenir ou l’annuler. La modification d’une durée et la réouverture après annulation restent à prévoir.
- VS01 · File par période et état. Les dossiers à traiter incluent signalements, justificatifs déposés et corrections. Choisir Tous pour retrouver une décision passée.
- VS02 · Le contrôle initial rend le signalement visible à la famille. Une annulation avant publication reste interne. Une annulation après publication reste dans l’historique familial et sort des cumuls. La décision porte sur la version consultée.
- P04 · La justification est modifiable pendant l’attente. PDF, JPG ou PNG facultatif de 300 Ko au maximum. Le remplacement ajoute une version. Après refus ou complément, le parent peut redéposer. Le motif de la décision est obligatoire pour un refus, un complément ou une annulation.
- E20 et E21 · Lecture des statuts et de l’historique sans explication privée ni pièce jointe. Le changement libre de rôle permet néanmoins de consulter les autres vues dans cette démonstration.
- DIR01 · Bilan par classe et élève, période, heures d’absence et minutes de retard. Une absence justifiée reste une absence. L’export contient une ligne par événement confirmé non annulé, sans pièce ni commentaire.

## Données et limites

La clé eduFamilyV2 contient deux dossiers. Chaque objet school contient calls par date et heure, et events avec état, version, visibilité, historique et dépôts. Les notifications sont locales. L’horaire hebdomadaire est fictif. Le prototype vérifie la version en mémoire dans une seule page. Il ne synchronise pas plusieurs onglets ou appareils. Les pièces sont encodées dans le stockage du navigateur. Utiliser des données fictives uniquement. Un dépassement du quota laisse les modifications en mémoire.

Pour la production, prévoir une identité vérifiée par personne, des périmètres école/site/année/classe/séance, des liens familiaux explicites, une persistance serveur avec unicité et contrôle de version, un stockage protégé des pièces et de véritables notifications.
