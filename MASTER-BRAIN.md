## [V15.4 · Dix connexions réelles validées](V15.4.md)

Recette partielle. Récupération réelle, droits en session et recette hébergée restent à valider avant V16.

## [V15.3 · Permissions ciblées](V15.3.md)

51 contrôles locaux réussis. Portées classe et enfant pour Planning, Cours et Notes avec opérations limitées. Recette des e-mails réels en attente.

## [V15.2 · Provisionnement](V15.2.md)

50 contrôles SQL locaux réussis. Invitation et activation raccordées, envoi réel à valider. Portées fines encore bloquées. Production bloquée.

## [V15.1 · Contrôle des accès](V15.1.md)

48 contrôles SQL en local. Abonnements par client, activation par site et restrictions par action pour les délégations de portée établissement. Étape suivante — provisionnement et recette Auth réelle en environnement isolé. Production bloquée.

## Revue V4.8 à V15 · Production bloquée

12 migrations validées en base isolée, 42 contrôles SQL, 8 recettes historiques et 28 vues Chromium. Auth simulée. Priorités restantes — droits V12, activation effective V13 et recette Supabase avec comptes de test. V4.3 reportée. Les indications historiques ci-dessous sont à lire avec la [roadmap révisée](docs/livraisons/REVUE/REPRISE.md) et les [preuves](docs/livraisons/REVUE/preuves.txt).

## 1er janvier 2027 · V15 · Validation générale et préparation de production (mode série)

Branche opencode/v15-production issue de opencode/v14-mobile. Aucune migration SQL. Cartographie, matrice des droits effectifs, dossier de décision, recette finale. Verdict : BLOQUÉ pour la production sans preuves SQL et recette navigateur. V4.3 reporté sans date.

## 1er janvier 2027 · V14 · Applications iOS et Android (mode série)

Branche opencode/v14-mobile issue de opencode/v13-superadmin. Aucune migration SQL. PWA : manifest.json, service-worker.js, intégration dans EduMaroc-Connecte.html (manifest + enregistrement service worker). Choix d'intégration documenté : PWA, application installée, binaire de test, publication réelle distincts. Recette RECETTE-V14.md, reprise docs/livraisons/V14/REPRISE.md. Tests locaux RÉUSSI ; tests navigateur mobile et appareils physiques NON TESTÉS.

## 1er janvier 2027 · V13 · Super Admin, clients et abonnements (mode série)

Branche opencode/v13-superadmin issue de opencode/v12-config. Migration 20270101210026_saas_v13.sql écrite non appliquée, fonction public.edu_saas, clients, sites, abonnements, offres catalogue, facturation SaaS simulée, module saas13.js, route SA13. Recette RECETTE-V13.md, reprise docs/livraisons/V13/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V12 · Paramétrage et délégations (mode série)

Branche opencode/v12-config issue de opencode/v11-rh. Migration 20270101210025_config_v12.sql écrite non appliquée, fonction public.edu_config12, modules, rôles, permissions, assignations, identité visuelle, module config12.js, route DIR12. Recette RECETTE-V12.md, reprise docs/livraisons/V12/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V11 · Personnel et RH (mode série)

Branche opencode/v11-rh issue de opencode/v10-services. Migration 20270101210024_rh_v11.sql écrite non appliquée, fonction public.edu_rh, personnes, contrats, congés, remplacements avec périmètre et révocation, module rh11.js, route DIR11. Recette RECETTE-V11.md, reprise docs/livraisons/V11/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V10 · Transport, cantine, garderie et activités (mode série)

Branche opencode/v10-services issue de opencode/v9-communication. Migration 20270101210023_services_v10.sql écrite non appliquée, fonction public.edu_services, quatre modules activables, capacité atomique avec liste d’attente et idempotence, contrôle de remise garderie, module services10.js, routes DIR101/P101/E101. Recette RECETTE-V10.md, reprise docs/livraisons/V10/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V9 · Communication et notifications (mode série)

Branche opencode/v9-communication issue de opencode/v8-finance. Migration 20270101210022_communication_v9.sql écrite non appliquée, fonction public.edu_communication, destinataires autorisés dédupliqués, contrôle des mandats à la publication, notifications à clé unique au contenu générique, module communication9.js, routes DIR91/P91/E91. Recette RECETTE-V9.md, reprise docs/livraisons/V9/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V8 · Facturation et encaissement (mode série)

Branche opencode/v8-finance issue de opencode/v7-evaluations. Migration 20270101210021_finance_v8.sql écrite non appliquée, fonction public.edu_finance, centimes entiers MAD, pièces émises immuables, encaissements idempotents, avoir compensatoire, réconciliation paiements32, module finance8.js, routes DIR81/P81. Recette RECETTE-V8.md, reprise docs/livraisons/V8/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V7 · Évaluations, notes et bulletins (mode série)

Branche opencode/v7-evaluations issue de opencode/v6-cours-devoirs. Migration 20270101210020_notes_v7.sql écrite non appliquée, fonction public.edu_notes, calcul serveur normalisé /20 arrondi à 2 décimales, zéro distinct des autres statuts, publication indépendante, module notes7.js, routes DIR71/ENS71/E71/P71. Recette RECETTE-V7.md, reprise docs/livraisons/V7/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V6 · Cours, devoirs et remises (mode série)

Branche opencode/v6-cours-devoirs issue de opencode/v5-3-planning. Migration 20270101210019_cours_v6.sql écrite non appliquée, fonction public.edu_cours, remises idempotentes, corrections diffusées uniquement après publication, module cours6.js, routes DIR61/ENS61/E61/P61. Recette RECETTE-V6.md, reprise docs/livraisons/V6/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V5.3–V5.5 · Planning, conflits et publication (mode série)

Branche opencode/v5-3-planning issue de opencode/v5-2-affectations. Migration 20270101210018_planning_v53.sql écrite non appliquée, fonction public.edu_planning, moteur de conflits bloquants, publication versionnée, routes DIR53/P53/E53. Recette RECETTE-V53.md et reprise docs/livraisons/V5.3/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V5.2 · Affectations (mode série)

Branche opencode/v5-2-affectations issue de opencode/v5-1-referentiels. Migration 20270101210017_affectations_v52.sql écrite non appliquée, fonction public.edu_affectations, écran Direction Affectations (DIR52), contrôle de classe/site/niveau/matière/enseignant, modification versionnée et archivage journalisé. Recette RECETTE-V52.md, reprise docs/livraisons/V5.2/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V5.1 · Référentiels d'organisation (mode série)

Branche opencode/v5-1-referentiels issue de opencode/v4-8-coherence. Migration 20270101210016_organisation_v51.sql écrite non appliquée, module Direction organisation51.js, onglet Organisation, route DIR51, classes32 et cycle32 conservés comme source unique des places. Recette RECETTE-V51.md et point de reprise docs/livraisons/V5.1/REPRISE.md. Tests locaux RÉUSSI ; SQL et navigateur NON TESTÉS.

## 1er janvier 2027 · V4.8 · Intégrité et cohérence (mode série)

Base develop 504afa8, branche opencode/v4-8-coherence. Tranche 1 livrée : audit des liens Auth, mandats par enfant et documents (schéma edu_audit48, migration écrite non appliquée), écran Direction → Qualité des données (DIR48) avec vue générale, anomalies, détail et révocation journalisée. Parcours et limites dans RECETTE-V48.md, point de reprise dans docs/livraisons/V4.8/REPRISE.md. Tests locaux node tests.cjs RÉUSSI ; SQL et navigateur NON TESTÉS sur edumaroc-dev sans accès dashboard. V4.3 reste reportée.

## 1er janvier 2027 · V4.5 à V4.7 · Développement

Voir RECETTE-V47.md et Rapport-EduMaroc-V47.html. Ouvrir EduMaroc-Connecte.html. P24 et E32 utilisent les mandats actifs et le stockage privé. Le transfert passe par les deux directions et conserve la source. La fusion est logique et réversible pendant sept jours. Conserver le design et les parcours historiques, la séparation par site et les contrôles serveur. V4.3 reste reportée. Les notes suivantes sont historiques.

## 1er janvier 2027 · V4.2.1 puis V4.4

Référence active dans ROADMAP.md et RECETTE-V44.md. Ouvrir EduMaroc-Connecte.html sur données fictives. Préserver les parcours Parent et Élève, le design, les contrôles serveur et la séparation des établissements. Le super admin fixe les modules inclus. Chaque direction gère les rôles locaux. Toute extension doit avoir une portée, un contrôle serveur, une migration et des tests de non-régression. V4.3 reportée sans date, même après commercialisation. Les entrées suivantes sont historiques.

## V4.2 · Familles et responsables · 1er janvier 2027

Ouvrir EduMaroc-Connecte.html. Lire RECETTE-V42.md et Rapport-EduMaroc-V42.html. Chaque adulte reçoit des droits par enfant et par site. Les personnes à contacter en urgence, les autorisations de sortie, les droits financiers et l’autorité légale restent distincts. Aucun rapprochement automatique des anciens élèves. Conserver le design et les contrôles Parent et Élève. V4.3 reportée. Les notes précédentes restent ci-dessous.

## V4.1 · 1er janvier 2027 · Référentiel élèves

Ouvrir EduMaroc-Connecte.html et consulter RECETTE-V41.md. L’inscription validée alimente une fiche par établissement et matricule. Les corrections, les comptes et les années restent distincts. La prochaine étape V4.2 concerne les familles, responsables et droits individuels. Les notes suivantes conservent l’historique de développement.

## V3.3 · Finalisation des inscriptions · 1er janvier 2027

Référence actuelle dans RECETTE-V33.md. Utiliser EduMaroc-Connecte.html. Les confirmations par e-mail, documents personnalisés, matricules, signatures nominatives, dérogations et clôtures sont intégrés. La compatibilité officielle Massar reste ouverte. Conserver le design et la méthode Parent et Élève. Les paragraphes suivants présentent les jalons précédents.

## V3.2 · 1er janvier 2027

Voir RECETTE-V32.md pour le parcours actuel. Le HTML connecté traite les places, le matricule, les paiements déclarés, les documents, les accès et les transferts. Validation Massar limitée aux essais synthétiques. La confirmation d’un nouveau compte par e-mail reste à tester. Les versions précédentes ci-dessous constituent l’historique.

## V3.1 · 1er janvier 2027 · environnement de développement

Ouvrir EduMaroc-Connecte.html. La référence actuelle est RECETTE-V31.md. Le formulaire sur invitation, les fiches famille et élève, la fratrie, les règles de site, la délégation, les pièces, le cycle administratif et le pont XLSX sont intégrés. Le premier pilote V3 est archivé. Sa procédure de candidature a été désactivée.

Conserver la méthode Parent et Élève, le design et la séparation des établissements. Poursuivre par le rattachement au référentiel des élèves, les classes, les comptes et les modèles Massar représentatifs. Les notes des anciennes versions restent ci-dessous.

## V2.2 et début V3 · 31 décembre 2026

Ouvrir EduMaroc-Connecte.html. Le même fichier regroupe l’assiduité V2.2 et le pilote V3 de préinscription pour les parents déjà connectés et la direction. Consulter RECETTE-V22.md et ROADMAP.md. Les versions suivantes décrites plus bas sont les archives de développement.

Le parcours prioritaire continue par le formulaire public de candidature, la fiche complémentaire configurable, les pièces, le secrétariat, les règles de validation et l’inscription définitive. Conserver les couleurs, partir du parent et de l’élève, puis remonter aux rôles qui produisent les données. Les modules et responsables initiaux relèvent du SaaS. L’établissement décide des délégations.

## V2.1 • Assiduité connectée

Consulter RECETTE-V21.md. EduMaroc-Connecte.html utilise dix comptes Supabase et une base de test partagée. Les indications sur le mode local ci-dessous concernent EduMaroc-Assiduite.html, conservé pour les autres parcours.

# EduMaroc OS • Point de reprise Mobile V2

Ouvrir EduMaroc-Assiduite.html dans un navigateur. Aucune installation et aucun compte. Les fichiers du ZIP servent à reprendre le développement. Le HTML constitue une démonstration séparée de l’ERP Portails. Ne pas remplacer son stockage ni ses fichiers.

## Vision à conserver

Une plateforme partagée par plusieurs écoles indépendantes et groupes, avec leur propre identité. Le Super Admin gère les clients, le responsable contractuel et les modules souscrits. La direction cliente gère son organisation, ses utilisateurs et ses délégations. Les parents et les élèves n’ont accès qu’aux dossiers autorisés. Un seul produit mobile doit servir les deux publics.

Partir de l’expérience finale Parent et Élève. Pour chaque action, remonter du résultat visible vers les données, l’opération, le métier qui la produit et les règles de validation. Terminer un circuit avant de généraliser. Ne pas sacrifier les détails des 40 fiches de chaque profil pour remplir l’accueil.

## Reprise rapide

1. Lire PROGRESS.md et TESTS.md pour distinguer comportement vérifié et simulation.
2. Lire PARENT.md puis ELEVE.md. Les codes P01 à P40 et E01 à E40 restent stables.
3. Chercher les mêmes identifiants dans ROUTES.json, WORKFLOWS.json, DATA-MAPPING.json et PERMISSIONS.json. Ce sont des index de travail. Le moteur actuel est dans app.js et attendance.js.
4. Vérifier P04 et E20 dans CIRCUIT-ABSENCES.md puis attaquer P08, P09 et E06 à E10. Conserver les liens entre les deux profils.
5. Pour chaque évolution, mettre à jour le code, les tests, les fiches et CHANGELOG.md. Exécuter python build.py puis node tests.cjs dans le répertoire extrait. La reconstruction écrase les deux fiches et les quatre index. Modifier leurs sources dans modules.txt et build.py.

## Conditions de fin

Pour chaque parcours décrire les écrans, boutons, champs, états vides, erreurs, annulations, validations, permissions, visibilité, notifications, historique et critères de test. Contrôler le mobile, le bureau et les cas de changement de dossier. Distinguer les fonctionnalités locales de celles qui requièrent un serveur ou une application native.

## Phrase de reprise

EduMaroc — méthode Parent/Élève. Lis MASTER-BRAIN.md et PROGRESS.md du dernier ZIP. Garde le bleu nuit et le vert. Repars du parcours utilisateur indiqué et remonte jusqu’au métier producteur, avec ses permissions et son test de bout en bout.
