# EduMaroc OS · Recette V3.3

1er janvier 2027 · Développement · Données scolaires fictives uniquement

Le fichier EduMaroc-Connecte.html du dépôt est identique au fichier autonome EduMaroc-V33.html. Une connexion internet est requise. Le guide RECETTE-V32.md décrit le parcours normal. Les opérations ci-dessous le complètent.

## Comptes et confirmation

Un compte Auth a été créé, le lien de confirmation reçu a été utilisé et la confirmation vérifiée dans Supabase. Le test dans Chromium a vérifié la connexion, la vue sans affectation scolaire et la déconnexion. Un compte confirmé doit aussi être relié au dossier par la direction. La première adresse saisie par erreur n’a reçu aucun rôle scolaire. Les identifiants ne font pas partie de cette livraison Git.

Pour un nouveau parent ou élève, la direction ouvre la fiche inscrite, puis Affectation et comptes. Elle saisit l’adresse exacte et transmet le code au destinataire en privé. Le destinataire crée le compte si nécessaire, confirme son e-mail et saisit le code dans Activer le compte confirmé. Ne jamais transmettre un mot de passe ou le lien de confirmation au secrétariat. Un compte de test sans rôle ne donne pas accès au portail Super Admin.

## Direction

- Ouvrir Préinscriptions → Personnalisation → Documents et matricules. Choisir un PNG ou JPEG, une couleur et un préfixe. Exemple de numérotation avec préfixe ATLAS, largeur 5 et prochain nombre 302 → ATLAS-00302. Les numéros utilisés sont ignorés. Les matricules déjà délivrés sont conservés.
- Dans un dossier, utiliser Accorder un délai pour une pièce manquante. Préciser la raison et une date limite dans l’année à venir. La pièce reste indiquée manquante. Après expiration, le contrôle ou la confirmation est bloqué tant qu’elle n’a pas été déposée ou que le délai n’a pas été renouvelé. Une inscription déjà confirmée ne sera pas annulée automatiquement.
- Pour une demande admise, la dérogation de paiement peut abaisser le minimum requis avec un motif. Elle ne réduit pas la dette. Un contrat signé doit être retiré avant modification des frais.
- Sur un dossier transmis, le parent ou la direction peut enregistrer un désistement. Après inscription, la direction distingue un abandon de scolarité d’une annulation administrative. Ces opérations sont définitives dans cette version. La place est libérée, les versements restent dans le registre, les accès en attente sont retirés. Aucun remboursement automatique.
- Le journal de la direction affiche les 150 dernières interventions sur le site. Chaque fiche affiche les opérations qui lui sont rattachées, avec acteur, date et détails disponibles. Les anciens événements ne sont pas reconstitués. Le journal couvre les actions de gestion de la procédure d’inscription, sans tracer chaque lecture ou téléchargement.

## Signer

Après admission, le parent rattaché ouvre Contrat et consulte le document. Dans la rubrique de signature, il saisit son nom, accepte les conditions et confirme. Après actualisation, la direction contresigne avec son propre compte. Le document imprimable reprend les noms et les horodatages. La direction peut retirer les signatures avec motif. Les informations de l’accord précédent sont alors archivées. Les signatures sont des déclarations nominatives authentifiées, sans certificat de signature qualifiée. Elles restent facultatives pour valider l’inscription. Les familles sans compte peuvent utiliser le contrat imprimé.

## Excel et Massar

La direction ou le secrétariat ouvre Massar → Comparer deux classeurs XLSX. Sélectionner une référence et le fichier à contrôler, puis la ligne de titres commune. Ce contrôle local compare les noms et l’ordre des feuilles, les positions et le texte des colonnes. Les fichiers ne sont pas transmis pendant la comparaison. L’import reste une opération séparée. Le contrôle des codes manquants et en double s’effectue dans Excel → Importer ou exporter.

Aucun classeur officiel vierge de la campagne d’inscription n’a pu être vérifié. Une comparaison réussie ne valide ni les règles internes de Massar ni le retour du fichier dans le portail. Aucun fichier d’élèves réels n’a été utilisé.

## Tests exécutés

| Contrôle | Résultat |
|---|---|
| Confirmation par e-mail, connexion sans rôle et déconnexion | Réussi |
| Chromium sur Supabase, dépôt PDF, admission, signature parent, contresignature, confirmation, lecture des documents et réinscription | Réussi |
| Invitation sans compte, export et aperçu XLSX | Réussi |
| Logo et couleur du certificat sur données locales | Réussi |
| Structures XLSX identiques puis titre différent | Réussi |
| En-têtes français et arabes, doublon et code manquant sur classeurs synthétiques | Réussi |
| SQL V3.3, trois clôtures, conservation de versement, dérogations, expiration, renouvellement, blocage d’un changement tarifaire après signature, matricule et historique | Réussi |
| SQL V3.1 et V3.2, fratrie, délégation, paiements, attente, transfert et rattachement des comptes fictifs | Réussi |
| Rendus Node des cinq profils connectés et 160 rendus du prototype local | Réussi |

Le navigateur de recette utilise un relais HTTPS Python. Les tests SQL sont transactionnels et annulés après vérification. Les scénarios couverts ne constituent pas une preuve exhaustive de toutes les combinaisons possibles. Les appareils physiques, la délivrabilité à grande échelle, l’accès réseau direct en production et les essais Massar officiels restent à valider. Revoir les alertes Supabase relatives aux fonctions privilégiées, aux tables privées et à la protection des mots de passe avant le déploiement.

## Rejouer

Exécuter python build_connected.py, node tests.cjs et node tests/connected.cjs. Avec Playwright Python, Chromium et openpyxl, lancer python tests/structure33.py et python tests/massar32.py. Pour les parcours en ligne, consulter RECETTE-V32.md. Le script tests/confirmation33.py attend en argument un fichier JSON privé avec les champs email et password pour un compte confirmé sans rôle. Les tests ne réexpédient aucun e-mail. Les scripts SQL tests/recette31.sql à tests/recette33.sql supposent les jeux fictifs du projet de développement.
