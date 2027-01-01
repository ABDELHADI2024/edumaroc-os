## [V15.1 · Contrôle des accès](V15.1.md)

48 contrôles SQL en local. Abonnements par client, activation par site et restrictions par action pour les délégations de portée établissement. Étape suivante — provisionnement et recette Auth réelle en environnement isolé. Production bloquée.

## Revue V4.8 à V15 · Production bloquée

12 migrations validées en base isolée, 42 contrôles SQL, 8 recettes historiques et 28 vues Chromium. Auth simulée. Priorités restantes — droits V12, activation effective V13 et recette Supabase avec comptes de test. V4.3 reportée. Les indications historiques ci-dessous sont à lire avec la [roadmap révisée](docs/livraisons/REVUE/REPRISE.md) et les [preuves](docs/livraisons/REVUE/preuves.txt).

## V15 · Validation générale et production · Contrôles

python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs : **RÉUSSI** (toutes les versions V4.8 à V14). Tests SQL et navigateur : **NON TESTÉ**. Voir RECETTE-V15.md et docs/livraisons/V15/REPRISE.md.

## V14 · Applications iOS et Android · Contrôles

python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs : **RÉUSSI**. Tests navigateur mobile et appareils physiques : **NON TESTÉ**. Voir RECETTE-V14.md et docs/livraisons/V14/REPRISE.md.

## V13 · Super Admin et abonnements · Contrôles

python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs : **RÉUSSI**. Migration edu_saas et navigateur sur edumaroc-dev : **NON TESTÉ**. Voir RECETTE-V13.md et docs/livraisons/V13/REPRISE.md.

## V12 · Paramétrage et délégations · Contrôles

python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs : **RÉUSSI**. Migration edu_cfg12 et navigateur sur edumaroc-dev : **NON TESTÉ**. Voir RECETTE-V12.md et docs/livraisons/V12/REPRISE.md.

## V11 · Personnel et RH · Contrôles

python build.py, python build_connected.py, node tests.cjs, node tests/connected.cjs : **RÉUSSI**. Migration edu_rh et navigateur sur edumaroc-dev : **NON TESTÉ**. Voir RECETTE-V11.md et docs/livraisons/V11/REPRISE.md.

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

## V5.2 · Affectations · Contrôles

`python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` : **RÉUSSI**. Migration edu_affectations et navigateur sur edumaroc-dev : **NON TESTÉ**. Voir RECETTE-V52.md et docs/livraisons/V5.2/REPRISE.md.

## V5.1 · Référentiels · Contrôles

`python build.py`, `python build_connected.py`, `node tests.cjs`, `node tests/connected.cjs` : **RÉUSSI**. Migration edu_organisation et scénarios navigateur sur edumaroc-dev : **NON TESTÉ**. Voir RECETTE-V51.md et docs/livraisons/V5.1/REPRISE.md.

## V4.8 · Tranche 1 · Contrôles

`node tests.cjs` : 160 pages contrôlées, scénarios partagés et séparation des dossiers, appel, catalogue DIR48, migration et fonctions audit RÉUSSI. `python build.py` : RÉUSSI. Non testé : exécution SQL de edu_audit48 sur base isolée, scénarios navigateur DIR48 et révocation sur edumaroc-dev (accès dashboard absent). Voir RECETTE-V48.md.

## 1er janvier 2027 · V4.5 à V4.7 · Développement

Voir RECETTE-V47.md et Rapport-EduMaroc-V47.html. Ouvrir EduMaroc-Connecte.html. P24 et E32 utilisent les mandats actifs et le stockage privé. Le transfert passe par les deux directions et conserve la source. La fusion est logique et réversible pendant sept jours. Conserver le design et les parcours historiques, la séparation par site et les contrôles serveur. V4.3 reste reportée. Les notes suivantes sont historiques.

# Contrôles

## Exécutés avec Node.js

Le script tests.cjs charge le JavaScript du fichier HTML dans un environnement avec éléments simulés. Il contrôle la génération des 80 pages pour chacun des deux dossiers, les groupes de navigation et la syntaxe des boutons produits. Il vérifie également la justification, la séparation entre les deux dossiers, une remise, le paiement partiel, le rejet du dépassement, le reçu, la restriction de la route Factures, l’autorisation de sortie, le cloisonnement des messages et une demande.

## À vérifier dans un navigateur réel

1. Ouvrir la page dans Chrome ou Safari et contrôler la largeur à 360, 390, 768 et 1280 pixels. Vérifier le défilement horizontal des jours et la barre basse.
2. Déposer un justificatif fictif, vérifier l’affichage puis basculer vers l’élève et revenir. Changer d’enfant, l’autre dossier reste indépendant.
3. Vérifier les pièces jointes sur téléphone, le refus des fichiers trop lourds, la persistance après fermeture et le comportement en cas de quota épuisé.
4. Tester l’impression PDF et l’ouverture des fichiers de calendrier dans une application compatible. Tester le clavier et le lecteur d’écran.
5. Vérifier la réinitialisation du dossier et le comportement du bouton Retour.

Le rendu, les téléchargements et les interactions tactiles ne sont pas validés par les tests Node.js.

## V2 · Contrôles automatisés supplémentaires

Le script parcourt les trois écrans métier pour chacun des deux dossiers, puis teste une feuille incomplète, un brouillon, une durée invalide, une transmission répétée, la non-publication avant contrôle, une confirmation, deux versions de justificatif, une décision périmée en mémoire, une demande de complément, un refus, une acceptation, une correction et une annulation. Les vues élève et direction sont vérifiées pour l’absence du texte confidentiel. Le bilan passe de deux heures à une après annulation.

Le test de conflits concerne uniquement l’état JavaScript en mémoire. Aucune synchronisation serveur ou entre onglets. Contrôler manuellement les sélecteurs de date et de rôle, le passage en mode paysage, les pièces jointes et l’ouverture du CSV.
