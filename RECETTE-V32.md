# EduMaroc OS · V3.2 · 1er janvier 2027

Version de développement, réservée aux données fictives. Le fichier EduMaroc-Connecte.html du dépôt correspond à EduMaroc-V32.html. Utiliser une connexion Internet. Les accès de test restent séparés du dépôt et de l’archive.

## Mode d’emploi

1. **Direction** — Ouvrir Préinscriptions, puis Classes et places. Saisir l’année, le niveau exact, le nom et la capacité. Reprendre ces trois premiers champs à l’identique pour modifier la capacité. Pour les essais, Agdal propose 6e A et Salé 6e B, chacune avec 24 places pour 2027/2028.
2. **Famille** — Suivre RECETTE-V31.md pour déposer le dossier. Le secrétariat contrôle les pièces. La direction ouvre Frais sur une fiche vérifiée ou admise. Par défaut, les frais sont nuls. Pour un paiement intégral, saisir le total comme minimum. Pour un acompte, saisir un montant inférieur. Un minimum nul autorise le paiement différé. Les conditions sont du texte libre.
3. **Direction** — Admettre puis enregistrer les sommes déjà reçues, chacune avec une référence distincte. Cette fonction tient un registre en MAD sans débiter de carte. Un solde est affiché et un paiement supérieur au reste est refusé. Les quittances, remboursements et échéanciers automatiques relèvent de la comptabilité.
4. **Direction** — Sélectionner la classe ou conserver le choix automatique. Confirmer l’inscription définitive. Une place disponible est attribuée en priorité dans la classe compatible la moins remplie en nombre d’élèves. Le minimum doit être atteint. Sans place compatible, l’élève reste admis et apparaît dans la liste d’attente. Après ouverture de places, relancer les confirmations dans l’ordre de la file. Les demandes antérieures compatibles sont prioritaires. Les changements de classe sont possibles depuis Affectation et comptes. Un changement vers une classe complète conserve la place actuelle.
5. **Parent et direction** — Actualiser le dossier. Le matricule interne suit les réinscriptions du même établissement. Un transfert crée un nouveau matricule local. Les anciens dossiers inscrits avant V3.2 doivent être affectés manuellement une première fois. Le projet de contrat est imprimable dès l’admission. Le certificat exige une inscription et une classe. Autoriser les fenêtres d’impression pour enregistrer en PDF. Modèles de démonstration à faire adapter avant usage officiel, sans signature électronique.
6. **Comptes** — Sur la fiche inscrite, la direction saisit l’adresse du destinataire pour chaque profil manquant. Transmettre le code de 72 heures en privé. Depuis l’écran de connexion, ouvrir Créer ou activer mon compte. Créer le compte avec la même adresse, confirmer l’e-mail si demandé puis utiliser Activer le compte confirmé. Si le compte existe déjà, utiliser directement l’activation. Un compte correspond à un rôle et un site. Les adresses parent et élève doivent être distinctes. L’élève consulte Mes inscriptions. Le lien administratif ne crée pas de présence dans le registre pédagogique de démonstration 2026/2027.
7. **Transfert** — Après accord de la famille, la direction de départ indique le code de l’établissement destinataire, par exemple sale ou agdal. Remettre le code temporaire uniquement à la direction concernée. Elle ouvre Recevoir un transfert. Le dossier entrant reprend les données d’identité et de contact nécessaires, sans les pièces, paiements ni accès du premier site. L’école d’arrivée demande ses propres pièces et contrôle l’inscription. La place de départ est libérée à la confirmation finale. L’ancien enregistrement reste consultable comme transféré. Les comptes du premier site ne migrent pas automatiquement.

## Excel et Massar

Le menu Excel permet de choisir la feuille et la ligne de titres parmi les 30 premières lignes renseignées. Les correspondances suggérées en français et en arabe restent modifiables. Utiliser les colonnes séparées Nom et Prénom ou le nom complet. Activer Exiger un code Massar pour imposer la présence du code. L’aperçu signale les doublons sans distinction de casse dans le lot et dans les dossiers visibles de la rentrée 2027/2028. Le serveur vérifie aussi l’unicité par site et année. Les dossiers importés restent soumis aux exigences EduMaroc concernant les responsables, les dates, les téléphones et le niveau. Compléter les informations absentes dans le classeur avant import.

La recherche publique a porté sur le portail du ministère et les guides d’import en français et arabe. Le guide tiers https://eduschoolconnect.com/aide/importer-les-eleves-depuis-massar décrit la correspondance de colonnes. Aucun fichier officiel vierge d’inscription exploitable n’a été identifié. Les classeurs de test sont synthétiques. Le contrôle ne prouve ni la validité d’un identifiant auprès du ministère, ni l’acceptation d’un fichier par Massar. L’export reste un classeur EduMaroc. Une validation officielle nécessitera un modèle de référence de la campagne visée et un essai de retour autorisé.

## Résultats vérifiés

| Essai | Résultat |
|---|---|
| Chromium, Supabase, parent et deux directions | Brouillon, dépôt PDF, transmission, contrôle, admission, affectation automatique, matricule, lecture des deux documents, réinscription et séparation des sites réussis |
| Chromium, famille sans compte | Invitation, dossier reçu par la direction, export et aperçu XLSX réussis |
| Chromium, XLSX fictifs français et arabe | Détection des titres en deuxième ligne, nom et prénom réunis, date, code manquant et doublon réussis |
| Transaction SQL de développement annulée après vérification | Seuil de paiement, versement, classe complète, attente, affectation manuelle à la place libérée, transfert entre deux sites et activation des deux rôles sur comptes existants réussis |
| Régression SQL V3.1 | Délégation, fratrie, import, renouvellement et pièces obligatoires réussis |

Les tests Chromium connectés utilisent un relais HTTPS Python vers Supabase. Ils ne valident pas le réseau direct sur téléphone physique. La création par courriel est implémentée mais la réception et la confirmation du message n’ont pas été testées. Aucun message réel n’a été envoyé. Les alertes Supabase relatives aux fonctions privilégiées, aux tables privées avec RLS et à la protection des mots de passe doivent être examinées avant production.

## Rejouer

Depuis le dépôt, lancer python build_connected.py, node tests/connected.cjs et node tests.cjs. Avec Python, Playwright, Chromium et openpyxl, lancer python tests/massar32.py. Pour les tests de développement, utiliser python tests/admission.py CHEMIN_JSON et python tests/invitation.py CHEMIN_JSON avec les accès fictifs hors dépôt. Ils ajoutent des dossiers fictifs. La variable CHROME permet de choisir le navigateur. Les scripts tests/recette31.sql et tests/recette32.sql s’exécutent sur le projet de démonstration et annulent leurs transactions. Les migrations sont versionnées dans supabase/migrations.
