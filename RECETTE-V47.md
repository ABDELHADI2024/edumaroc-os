# EduMaroc OS · Recette du 1er janvier 2027

La version connectée est EduMaroc-Connecte.html. Internet et un compte de test sont nécessaires. Les prototypes des branches main et feat/v4-6-transferts-approfondis restent intacts. Les écrans connectés sont réunis sur develop. L’ancienne simulation locale reste distincte.

## V4.5 · Documents

1. Direction Agdal → Dossiers et démarches → Documents et archivage. Choisir la fiche fictive Lina Amrani, nommer la pièce et déposer un PDF, JPG ou PNG de 15 Mo maximum. L’option « Réservé à la direction » empêche la publication.
2. Ajouter une version, vérifier les deux téléchargements puis publier. Le parent P24 et l’élève E32 voient uniquement la version courante publiée. L’enseignant et la direction d’un autre établissement n’y ont pas accès.
3. Archiver, placer dans la corbeille, restaurer. La restauration et le dépôt d’une nouvelle version reviennent en brouillon. Republier explicitement. Aucun effacement définitif automatique.
4. Une erreur de transfert de fichier peut laisser un brouillon. Réessayer via Ajouter une version. Le stockage et le catalogue sont deux opérations. Prévoir un contrôle des objets orphelins avant production.

Les dix profils de test étaient déjà reliés à Auth. Les droits reposent sur le site du profil, l’identité scolaire active, le compte élève affecté ou le mandat familial documents en cours. Le site est la frontière documentaire, même dans un groupe. Les tables de liens sont alimentées depuis les profils et rattachements, puis le mandat courant est vérifié à la lecture. Les métadonnées seules ne suffisent pas. Les anciennes écritures directes ont été fermées. La direction travaille dans le portail connecté.

## V4.6 · Transferts

- Parent Agdal titulaire du droit légal → Transferts → choisir Lina, Salé, une date et un motif. Cocher le consentement. Le motif est partagé, sans donnée sensible.
- Direction Agdal → Transmettre. Direction Salé → Accepter ou Refuser. Direction Agdal → Valider la sortie. Le parent peut annuler avant la confirmation.
- Direction Salé → à compter de la date prévue, choisir une classe de même niveau et année disposant de places puis confirmer. La sortie et la création du dossier sont atomiques. L’identifiant de transfert, les deux dossiers et l’ancien matricule restent traçables. Une nouvelle confirmation ne crée pas de seconde inscription.
- La destination reçoit l’identité, la date de naissance, le niveau, l’année et les coordonnées nécessaires du responsable. Les fichiers, données médicales, mandats et accès de l’école source ne sont pas copiés. L’école destinataire doit vérifier les responsables et activer les comptes locaux selon la procédure d’inscription.
- La demande expire après 14 jours. Seuls les sites avec direction rattachée sont proposés. Les notifications sont internes, contrôlées toutes les 30 secondes en session active. Le bouton Actualiser recharge le détail. Aucun envoi de courriel, de SMS ou de notification système.
- Pour préserver le compte d’essai, la confirmation finale est testée dans une transaction annulée. Dans le navigateur, terminer par une annulation.

## V4.7 · Rapprochement de fiches

Direction et Vie scolaire voient les paires du site partageant une date de naissance. Le score de 60 invite à vérifier, celui de 100 indique également des noms égaux après normalisation simple. Le score ne prouve jamais l’identité. Seule la direction peut choisir le matricule principal et justifier une fusion compatible. Les profils parent et élève doivent correspondre. La fiche secondaire est liée et archivée. La direction peut défaire la fusion sous sept jours. Les écritures financières, les places, les inscriptions, les droits et les pièces restent distincts. Une réconciliation métier supplémentaire est donc nécessaire si les deux fiches ont chacune un engagement actif. Aucune fusion automatique.

## Vérifications reproductibles

- Exécuter les scripts SQL de recette exclusivement sur DEV avec les profils de test. Les scripts recette31, 32, 33, 41, 42, 421, 44, 47 et isolation47 annulent leurs mutations. L’essai 32 libère temporairement le compte fictif pendant la transaction. Les fixtures demo44 et demo47 sont déjà installées.
- Lancer python build.py puis python build_connected.py, node tests.cjs et node tests/connected.cjs. Le test tests/javascriptcore47.py utilise JavaScriptCore GTK avec un DOM simulé.
- Lancer python tests/dossiers47.py avec le chemin du JSON privé des comptes en argument et CHROME défini sur Chromium. Ce test écrit des données fictives. Exécuter ensuite tests/isolation47.sql et python tests/rapport47.py.
- La recette navigateur utilise Chromium via Playwright avec relais HTTPS. Les largeurs 390, 768 et 1 440 pixels sont simulées. Firefox, Safari et les appareils physiques restent à valider. Un audit indépendant et une politique de conservation sont nécessaires avant utilisation réelle.
