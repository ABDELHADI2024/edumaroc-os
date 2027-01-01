# EduMaroc OS · Inscriptions V3.1

1er janvier 2027 · Développement · Données fictives uniquement

## Démarrer

Ouvrir EduMaroc-Connecte.html dans un navigateur récent avec Internet. Pour un déploiement web, utiliser HTTPS. Les comptes de développement sont fournis séparément. Cette version remplace le pilote V3 dont l’ancienne procédure de candidature a été désactivée. Les dossiers du pilote sont conservés. Une ancienne admission sans fiche doit être renvoyée au parent pour complément.

## Tester en deux fenêtres

1. Dans la première fenêtre, se connecter comme direction d’Agdal. Ouvrir Préinscriptions puis Paramétrer les prochaines inscriptions. Saisir un champ ou une pièce par ligne. Les pièces sont obligatoires pour le contrôle, les champs supplémentaires sont facultatifs. Un membre du personnel du site peut recevoir la délégation de secrétariat. Supprimer la délégation en sélectionnant Direction uniquement.
2. Dans la seconde fenêtre, se connecter comme parent d’Agdal. Ouvrir Préinscriptions puis Ajouter un enfant. Renseigner identité, naissance, niveau, au moins un responsable et téléphone. Les autres champs sont facultatifs. Enregistrer le brouillon. Déposer les pièces puis envoyer la demande. Pour un frère ou une sœur, ouvrir le lien correspondant sur la première fiche familiale. Le formulaire recopie les coordonnées et rattache le nouveau dossier à la même famille.
3. Dans la première fenêtre, utiliser Actualiser. Le secrétariat ou la direction peut demander un complément motivé ou vérifier le dossier complet. Après vérification, la direction admet, refuse ou demande une correction. Un dernier clic de la direction confirme l’inscription administrative.
4. Chez le parent, actualiser, filtrer par état et consulter la fiche et son historique. Une fois l’inscription confirmée, saisir le prochain niveau puis préparer la réinscription. Le dossier initial est conservé. Les coordonnées sont reprises. Les pièces et réponses personnalisées sont à renouveler.
5. Pour une famille sans compte, la direction ou son délégué génère un code et le communique en privé. Le code est valable 72 heures pour une demande. La famille ouvre le même HTML, saisit le code en page d’accueil et conserve sa référence INS après l’envoi. Le secrétariat assure les corrections, le dépôt des pièces et le suivi hors compte.

## Excel

Dans Préinscriptions, ouvrir Excel et télécharger un modèle vierge ou exporter les fiches visibles. Pour importer, choisir un classeur XLSX, la feuille et les colonnes. Vérifier l’aperçu avant confirmation. Première ligne de titres, 200 enfants maximum par lot, 5 Mo maximum. Conserver les téléphones et identifiants en texte. Utiliser AAAA-MM-JJ ou JJ/MM/AAAA pour les dates. Les numéros de série du calendrier Excel 1900 sont aussi pris en charge. Convertir les formules en valeurs avant import. Une erreur serveur annule le lot entier. Les dossiers importés arrivent au secrétariat pour contrôle. L’import ne crée aucun compte et ne déduit pas les liens familiaux.

Le champ Code Massar est importable et exportable. Aucun modèle officiel Massar n’a été validé. L’export standard contient les données communes, sans historique, pièces, état ou champs personnalisés. Ce fichier ne constitue pas une sauvegarde complète.

## Contrôles réalisés

- Chromium et Supabase de développement via relais HTTPS Python. Parent Agdal, direction Agdal, direction Salé, code sans compte. Brouillon, dépôt PDF, envoi, contrôle, admission, inscription et préparation de la rentrée suivante. Le dossier Agdal reste absent de la vue de Salé. Contrôle du débordement horizontal à 390, 768 et 1 440 pixels.
- Une invitation sans compte a abouti à une demande visible par la direction. Le classeur de fiches exporté a été rouvert dans l’aperçu d’import.
- Recette SQL avec annulation de transaction. Délégation et retrait, personnalisation, import, pièce obligatoire, complément, doublon, fratrie et renouvellement sans reprise des anciennes réponses.
- Node a vérifié le rendu des cinq profils connectés et les 160 rendus du prototype local.

## Rejouer depuis le dépôt

- python build_connected.py
- node tests/connected.cjs
- node tests.cjs
- python tests/admission.py CHEMIN_JSON
- python tests/invitation.py CHEMIN_JSON

Utiliser Python avec Playwright et Chromium. CHROME peut désigner l’exécutable. Les tests navigateur utilisent les comptes fictifs séparés, supposent la règle par défaut avec une seule pièce à Agdal et ajoutent des données de test. Le script tests/recette31.sql utilise uniquement les profils de démonstration dans une transaction annulée. Les migrations se trouvent dans supabase/migrations et s’appliquent par ordre chronologique après initialisation de la démo et liaison des comptes Auth.

## Limites avant production

La campagne initiale est fixée à 2027/2028. Le renouvellement incrémente l’année. L’inscription crée un état administratif dans le registre des candidatures. L’affectation à une classe, les paiements, l’activation des nouveaux comptes et la création dans le référentiel pédagogique restent à intégrer. Le secrétariat dispose d’un seul délégué par site. Les notifications automatiques d’assiduité ne concernent pas les inscriptions. Actualiser les dossiers après les interventions d’un autre utilisateur. Une actualisation ou un dépôt recharge la fiche. Enregistrer ses modifications avant de déposer une pièce.

Le relais de test ne valide pas le réseau direct sur les appareils des clients. Supabase signale les fonctions privilégiées exécutables, dont la fonction d’invitation sans compte, des tables privées avec RLS sans politique directe et la protection contre les mots de passe divulgués désactivée. Revoir ces points, les limites de requêtes, la protection des documents, la purge, le contrôle antivirus et la confidentialité avant toute utilisation avec de vraies familles.
