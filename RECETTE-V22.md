# V2.2 · Recette de développement

Ouvrir EduMaroc-Connecte.html dans un navigateur moderne. Utiliser les accès fictifs séparés. Une fenêtre par rôle. Choisir un créneau de semaine libre entre septembre 2026 et juillet 2027. La fermeture efface la session locale.

- Enseignant → Faire l’appel → choisir trois états → Transmettre. Pour une absence ou un retard, demander une correction motivée dans le registre.
- Vie scolaire → À traiter → corriger la durée, rejeter la demande ou annuler le signalement. Informer ensuite la famille. Une durée de 60 signifie absence, 1 à 59 signifie retard.
- Parent → À traiter → motif et pièce facultative → Valider. Un nouveau fichier remplace le lien au précédent. Seuls le parent lié et la vie scolaire du site peuvent télécharger la pièce active.
- Vie scolaire → demander un complément, refuser avec motif ou accepter. Élève et direction suivent les états publiés sans motif familial ni pièce jointe.

## Rejouer

Depuis la racine, exécuter python build_connected.py puis node tests/connected.cjs et node tests.cjs. Installer Playwright Python et Chromium. Utiliser python tests/browser22.py CHEMIN_JSON 1 avec le chemin privé et un décalage en jours depuis le 1er février 2027 pour une séance de semaine encore libre. CHROME permet de désigner un exécutable local. Captures dans evidence. Lancer python tests/extra22.py CHEMIN_JSON pour un doublon et une annulation. Ces tests ajoutent des données fictives.

## Limites

Le relais HTTPS de recette transmet les requêtes à Supabase depuis Python. Le test ne couvre donc pas le réseau direct et le CORS en conditions client. Les alertes sont internes à la page ouverte. Une saisie suspend la lecture automatique. Actualiser ou quitter remplace la saisie. En cas de conflit, recopier le texte avant actualisation. Pas de renouvellement de session ni de nettoyage des anciens fichiers. La validation MIME et taille ne remplace pas une analyse antivirus. Avant production, revoir le RPC privilégié, les politiques du schéma privé, les options Auth et la conservation des documents. Ne charger aucune donnée réelle.

## Début V3 · Préinscriptions

Avec un compte parent existant, ouvrir Accueil → Préinscriptions → Ajouter un enfant. Utiliser uniquement une identité fictive. Enregistrer un brouillon ou envoyer. La direction du site ouvre Préinscriptions, traite la candidature et peut demander une modification. Actualiser dans l’autre fenêtre. Le parent suit son numéro INS et peut corriger puis renvoyer le dossier. Une admission reste distincte de l’inscription administrative. Le pilote ne gère pas encore les familles sans compte, l’historique complet, la personnalisation des niveaux ni les pièces d’admission. Le contrôle de doublon porte sur parent, site, année, nom normalisé et date de naissance.

Rejouer avec python tests/admission.py CHEMIN_JSON. Chaque passage ajoute une candidature fictive.
