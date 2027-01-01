## [V15.2 · Provisionnement](V15.2.md)

50 contrôles SQL locaux réussis. Invitation et activation raccordées, envoi réel à valider. Portées fines encore bloquées. Production bloquée.

## [V15.1 · Contrôle des accès](V15.1.md)

48 contrôles SQL en local. Abonnements par client, activation par site et restrictions par action pour les délégations de portée établissement. Étape suivante — provisionnement et recette Auth réelle en environnement isolé. Production bloquée.

## Revue V4.8 à V15 · Production bloquée

12 migrations validées en base isolée, 42 contrôles SQL, 8 recettes historiques et 28 vues Chromium. Auth simulée. Priorités restantes — droits V12, activation effective V13 et recette Supabase avec comptes de test. V4.3 reportée. Les indications historiques ci-dessous sont à lire avec la [roadmap révisée](docs/livraisons/REVUE/REPRISE.md) et les [preuves](docs/livraisons/REVUE/preuves.txt).

## 1er janvier 2027 · V15 · Validation générale et préparation de production (mode série)

Voir RECETTE-V15.md et docs/livraisons/V15/REPRISE.md. Branche opencode/v15-production issue de opencode/v14-mobile. Rejouer python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs.

## 1er janvier 2027 · V14 · Applications iOS et Android (mode série)

Voir RECETTE-V14.md et docs/livraisons/V14/REPRISE.md. Branche opencode/v14-mobile issue de opencode/v13-superadmin. Rejouer python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs. Aucun secret dans le dépôt.

## 1er janvier 2027 · V13 · Super Admin, clients et abonnements (mode série)

Voir RECETTE-V13.md et docs/livraisons/V13/REPRISE.md. Branche opencode/v13-superadmin issue de opencode/v12-config. Rejouer python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs. Migration écrite non appliquée.

## 1er janvier 2027 · V12 · Paramétrage et délégations (mode série)

Voir RECETTE-V12.md et docs/livraisons/V12/REPRISE.md. Branche opencode/v12-config issue de opencode/v11-rh. Rejouer python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs. Migration écrite non appliquée.

## 1er janvier 2027 · V11 · Personnel et RH (mode série)

Voir RECETTE-V11.md et docs/livraisons/V11/REPRISE.md. Branche opencode/v11-rh issue de opencode/v10-services. Rejouer python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs. Migration écrite non appliquée.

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

Voir RECETTE-V52.md et docs/livraisons/V5.2/REPRISE.md. Branche opencode/v5-2-affectations issue de opencode/v5-1-referentiels. Rejouer `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs`. Migration écrite non appliquée.

## 1er janvier 2027 · V5.1 · Référentiels (mode série)

Voir RECETTE-V51.md et docs/livraisons/V5.1/REPRISE.md. Branche opencode/v5-1-referentiels issue de opencode/v4-8-coherence. Rejouer `python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs`. Migration écrite non appliquée au DEV partagé.

## 1er janvier 2027 · V4.8 · Tranche 1 (mode série)

Voir RECETTE-V48.md et docs/livraisons/V4.8/REPRISE.md. Branche opencode/v4-8-coherence, base develop 504afa8. `python build.py` puis `node tests.cjs` pour rejouer les contrôles locaux. La migration edu_audit48 est écrite mais non appliquée au DEV partagé ; aucun secret dans le dépôt. V4.3 reste reportée.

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

# EduMaroc OS • Développement

Ouvrir EduMaroc-Connecte.html pour le circuit des absences connecté à edumaroc-dev. Les profils de test sont fournis séparément. Voir RECETTE-V21.md. Ouvrir EduMaroc-Assiduite.html pour la simulation V2. Rapport-Chrome.html détaille la recette réelle du 31 décembre 2026 sur le fichier livré. Le test Python est une transcription pour les prochains passages. Son exécution en CI reste à vérifier.

## Rejouer

Depuis la racine, lancer `python build.py` et `node tests.cjs`. Dans un environnement de développement Python, installer `playwright==1.55.0`, puis lancer `python -m playwright install chromium` et `python tests/browser.py`. Le scénario utilise des fenêtres de 390 et 1280 pixels. Les captures produites iront dans evidence/. Le workflow GitHub est prévu pour les changements envoyés sur le dépôt, sous réserve que les Actions soient activées. Il ne synchronise pas automatiquement les nouveaux fichiers de chat.

## V2.1 connectée

Lancer python build_connected.py puis node tests/connected.cjs. La clé de supabase/config.json est exclusivement la clé publiable du projet. Aucune clé serveur ou donnée de connexion ne doit être ajoutée au dépôt.

Le schéma de départ est défini dans supabase/demo.sql et le circuit connecté dans supabase/migrations. Les identités Auth fictives et leurs rattachements ont été provisionnés séparément. Ces scripts ne recréent pas les identifiants. Utiliser uniquement des données fictives. Le site Riad reste vide. L’application connectée couvre uniquement les absences et les retards. Les autres modules de la V2 restent autonomes.
