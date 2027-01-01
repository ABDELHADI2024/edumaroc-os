# EduMaroc OS · Familles et responsables V4.2

1er janvier 2027 · Projet de développement · Données fictives uniquement

Ouvrir EduMaroc-Connecte.html avec Internet. La livraison autonome EduMaroc-V42.html contient le même code. Utiliser les comptes de démonstration séparés. Avant toute utilisation réelle, faire valider les procédures de sortie et les autorisations par l’établissement.

## Essayer avec deux fenêtres

1. **Direction Agdal** — Accueil → Familles et sorties → Ouvrir la famille. Vérifier l’élève, son matricule et les coordonnées déclarées à l’inscription. Un nom renseigné dans la candidature ne confère aucun droit automatique. Le titulaire initial conserve la gestion de son dossier, ses pièces, sa scolarité et ses frais. Il ne reçoit automatiquement ni l’autorité légale ni l’autorisation de retrait.
2. **Situation familiale** — Choisir ou écrire la situation, puis définir les consignes utiles au secrétariat. Une séparation, un divorce ou une garde alternée ne change jamais les droits sans intervention explicite. Ne pas copier d’actes judiciaires ou de numéros d’identité dans les champs libres.
3. **Ajouter une personne** — Saisir un nouveau contact ou sélectionner un adulte du même site. Le lien peut être Père, Mère, Tuteur, Grand-parent, Payeur ou toute autre relation. Le même adulte conserve son nom et son téléphone pour toute la fratrie du site. Définir séparément les droits, la priorité d’urgence et les dates de chaque enfant.
4. **Parent Agdal** — Accueil → Ma famille. Actualiser après une modification. La page affiche les seuls enfants autorisés, avec l’école et les droits de ce compte. Le titulaire d’un accès limité n’utilise pas le dossier administratif complet. Les informations déjà consultées ou téléchargées ne peuvent pas être retirées rétroactivement.
5. **Responsable supplémentaire** — La direction crée un code familial sur une fiche avec e-mail et le remet en privé. Le code expire après 72 heures et ne sert qu’une fois. Un nouveau compte utilise Autre responsable → Créer mon compte, confirme son e-mail puis choisit Associer mon compte confirmé. Un compte parent existant utilise Ma famille → Ajouter une école ou un enfant. Le code associe le compte à la personne locale et à ses liens autorisés. Contrôler tous les enfants associés avant de remettre le code.
6. **Plusieurs établissements** — Chaque direction prépare la fiche de son site et sa propre invitation pour la même adresse confirmée. Le compte parent voit un regroupement des enfants dans Ma famille. Aucun annuaire inter-écoles n’est ouvert à la direction. Le regroupement par compte ne constitue pas une preuve de filiation. Les opérations administratives complètes restent propres au site initial.
7. **Assiduité historique** — La direction peut relier manuellement un enfant au registre antérieur du même site après vérification de son identité. Ne pas relier des personnes différentes pour tester. Aucun rapprochement automatique. L’association est définitive dans cette interface. Tant qu’il n’y a pas de correspondance, le registre 2026/2027 conserve ses accès historiques. Après liaison, le portail familial publie les dates, durées et états aux responsables autorisés, sans motifs ni justificatifs. Le titulaire du registre initial doit aussi avoir les droits de gestion et d’assiduité pour justifier.

## Droits par enfant

| Autorisation | Effet |
|---|---|
| Responsable légal déclaré | Mention distincte. Le logiciel ne vérifie pas la validité juridique de cette déclaration. |
| Scolarité | Année, niveau, classe et matricule |
| Finances | Montants dus et restants, sans accès automatique aux autres rubriques |
| Documents | Téléchargement des pièces de l’inscription visible, sans sélection individuelle par fichier |
| Assiduité | Événements publiés du registre rattaché |
| Retrait | Possibilité de remise après contrôle par le personnel, dans la période autorisée |
| Gestion complète | Réservée au titulaire initial avec les trois droits scolarité, documents et finances. Inclut l’accès aux renseignements de sa candidature. Retirer ce droit si ces informations doivent rester confidentielles. |
| Urgence | Ordre de contact de 1 à 9, indépendant du retrait. Un téléphone est obligatoire. |

Les dates de début et de fin sont incluses, au fuseau Africa/Casablanca. Sans date, la durée est indéterminée. Suspendre un lien bloque les droits de cette personne pour cet enfant. Les autres enfants gardent leurs règles. Les droits d’un nouveau responsable n’incluent pas la signature du contrat du titulaire initial.

## Cas exceptionnels au secrétariat

- Le personnel délégué peut consulter les consignes, noter le résultat d’un appel, confirmer une remise et bloquer les sorties. Il ne peut pas modifier les droits ni lever le blocage. La direction décide des rétablissements.
- Une remise exige un lien actif, la permission de retrait, la vérification physique de l’identité, une observation et une confirmation. Le serveur contrôle à nouveau la version, la date et la consigne. Une autorisation périmée, un blocage ou une deuxième remise le même jour sont refusés. Le pilote gère une sortie par jour, sans retour intermédiaire. En cas de désaccord ou de réseau indisponible, faire intervenir la direction selon le protocole du site. Une capture d’écran n’est pas une autorisation.
- Le bouton Appeler ouvre le composeur du téléphone. Le résultat est saisi manuellement. Aucun appel, SMS ou avis automatique n’est émis par le serveur.
- Le journal familial conserve l’auteur, le motif, l’heure, la référence du lien et les détails disponibles. Le portail parent ne montre pas les autres fiches de contacts, le journal ni les consignes internes.

## Recette technique

Depuis le dépôt, lancer python build.py puis python build_connected.py. Exécuter node tests.cjs et node tests/connected.cjs. Les tests Chromium utilisent Playwright Python et un relais HTTPS vers le vrai projet Supabase de développement. CHROME peut désigner l’exécutable. Utiliser python tests/familles42.py CHEMIN_JSON et python tests/referentiel.py CHEMIN_JSON avec les comptes fictifs hors dépôt. Le test famille ajoute un contact fictif puis le suspend. Les captures sont conservées dans evidence. Les autres scénarios se trouvent dans tests/recette42.sql et utilisent une transaction annulée. Appliquer les migrations 009 et 010 dans cet ordre après la V4.1.

La recette ne prouve ni la sécurité de production ni la conformité des pratiques du site. Les alertes Supabase sur les fonctions privilégiées, le schéma privé et la protection des mots de passe restent à examiner. Les tests ne couvrent pas la réception d’un nouveau code familial par un tiers réel, la charge en production ou les appareils physiques.
