# EduMaroc · Essayer la personnalisation et la santé

Ouvrir EduMaroc-V44.html avec Internet et les comptes de test existants. Dans le ZIP, le même écran porte le nom EduMaroc-Connecte.html. Utiliser exclusivement des données fictives.

## 1 · Une nouvelle démarche après livraison

- Direction Agdal → Mon établissement → Modules et personnalisation. Vérifier les options de l’abonnement. L’école peut activer les options incluses. Les inclusions sont configurées côté serveur en attendant la console commerciale.
- Dans Rôles et accès, créer un rôle avec « Traiter les demandes » et l’attribuer au personnel concerné. Aucun droit de santé n’est nécessaire.
- Dans Formulaires et procédures, ajouter un nom, les champs et les étapes ordonnées. Associer un rôle attribué à chaque étape pour éviter une demande bloquée. Publier.
- Parent Agdal → Démarches → Demandes personnalisées → Demande de document. Choisir l’enfant et Attestation. Remplir le motif puis envoyer.
- Vie scolaire Agdal → Demandes personnalisées. Vérifier les réponses et écrire un message. Valider ou refuser. Le parent retrouve la décision avec Actualiser. La validation ne génère pas de PDF.
- Pour modifier le circuit, republier sous le même nom. Les dossiers ouverts gardent leur version. Suspendre ou republier une version antérieure si nécessaire.

Le modèle gère jusqu’à 20 champs et 10 étapes. Types disponibles — texte, nombre, date, case à cocher et liste. Une opération métier nouvelle comme un paiement externe exige du code, des contrôles et des tests. Ne jamais collecter de données médicales dans un formulaire générique.

## 2 · Une fiche par enfant et par responsable

1. Direction Agdal → Ouvrir l’espace santé → Inès Démo Santé. Autoriser ou retirer la déclaration d’un responsable légal lié à un compte. La direction ne lit pas le contenu médical par défaut.
2. Parent Agdal → même enfant. Remplir ou mettre à jour la déclaration fictive. Saisir un objet précis, choisir accord ou refus, donner une date de fin et confirmer. Tester le retrait d’un accord.
3. Vie scolaire Agdal → même enfant. Le rôle de démonstration cumule exceptionnellement lecture, incidents, contacts prioritaires et traitement des demandes. Séparer ces droits selon les missions réelles. Consigner un incident, les actions déjà réalisées et le bilan de clôture.
4. Ne pas appeler le numéro fictif. Le lien ouvre le composeur du téléphone. Le résultat est saisi manuellement. Aucun appel ou SMS automatique.
5. Direction Salé → vérifier que Santé est désactivée. L’élève ne dispose pas d’un accès médical par défaut.

Les décisions des responsables restent distinctes. Aucun arbitrage automatique en cas de conflit, aucune signature certifiée ni exécution d’acte. Avant production, valider confidentialité, durées de conservation, révocation, procédures d’urgence, droits des responsables et sécurité des comptes. La protection contre les mots de passe compromis reste à activer sur le projet de développement.

## 3 · Reproduire les essais

Les migrations SQL 011 à 014 sont appliquées au projet de développement. Le jeu tests/demo44.sql est déjà installé à Agdal. Ne pas le rejouer. Les scripts tests/recette421.sql, tests/recette44.sql et tests/recette42.sql annulent leurs mutations. Le parcours Chromium laisse des enregistrements fictifs. Depuis la racine du dépôt, avec Playwright installé et un fichier privé de comptes de test hors du dépôt, lancer les commandes suivantes.

    python build.py
    python build_connected.py
    node tests.cjs
    node tests/connected.cjs
    python tests/sante44.py /chemin/prive/comptes.json
    python tests/rapport44.py
