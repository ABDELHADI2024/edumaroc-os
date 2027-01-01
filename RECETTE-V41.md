# EduMaroc OS · Référentiel élèves V4.1

## Essayer

Ouvrir EduMaroc-Connecte.html, identique à EduMaroc-V41.html dans la livraison, avec une connexion Internet. Utiliser les comptes fictifs séparés. La base Supabase est un environnement de développement. Ne saisir aucune donnée réelle d’élève.

1. **Parent Agdal** — Accueil → Élèves et scolarité → Dossiers de mes enfants. Rechercher par nom ou matricule, ouvrir une fiche et consulter les huit onglets. Dans Corrections, choisir un champ, fournir la valeur et le motif. Pour une date, saisir AAAA-MM-JJ.
2. **Direction Agdal** — Accueil → Dossiers élèves → À corriger. Étudier la demande, préciser le motif et accepter ou refuser. Le parent utilise Actualiser. Les corrections validées mettent à jour la fiche de référence, sans modifier rétroactivement les contrats, justificatifs et formulaires d’origine.
3. **Élève** — Mon dossier présente l’identité et les années rattachées au compte. Le rôle élève peut demander une correction d’identité. Les comptes de démonstration historiques ne sont pas associés automatiquement à des enfants sur la seule base de leur nom.
4. **Enseignant** — La direction attribue la classe dans Dossiers élèves → Enseignants et classes. Sans affectation, la liste est vide. Une classe donne accès aux noms, matricules et années correspondantes, hors finances, coordonnées familiales, pièces et journal administratif.
5. **Secrétariat** — L’utilisateur délégué dans les préinscriptions peut traiter les corrections et consulter les données administratives du site. Un enseignant recevant aussi cette délégation agit avec ces droits supplémentaires.
6. **Direction** — Scolarité → Changer de classe ou de niveau. Une destination doit appartenir au même site et à la même année. Le contrôle de capacité et la priorité des dossiers en attente restent actifs. Un changement de niveau nécessite le retrait préalable du contrat signé. L’archivage masque la fiche du référentiel aux familles et enseignants sans annuler l’inscription. Restaurer depuis Archives.
7. **Personnalisation** — La direction crée jusqu’à 20 libellés dans le référentiel du site. Le secrétariat et la direction renseignent ces champs dans Identité. Ils sont visibles par le parent. Réserver ces champs à des informations partageables avec lui.
8. **Import et export** — La saisie au secrétariat ou l’import XLSX crée des candidatures. Leur validation est obligatoire pour alimenter le référentiel. L’export permet de télécharger la sélection filtrée. Le filtre Doublons possibles compare code Massar ou nom et date de naissance. La fusion reste prévue en V4.7.

## Règles de données

Une identité est créée à la confirmation définitive. Les années validées sont regroupées par site et matricule. La reprise initiale a donné cinq fiches pour cinq inscriptions et a conservé deux dossiers sans classe. La clé est locale à l’établissement. Lors d’un transfert, le site d’accueil attribue un matricule local distinct. Aucune donnée d’un autre site n’est affichée automatiquement. L’archivage n’altère ni les échéances ni les capacités. La confirmation d’une nouvelle année réactive le dossier.

Les cartes et fiches imprimables sont des documents de démonstration. La carte nécessite une classe et une inscription active. L’assiduité de la base historique 2026/2027 utilise encore ses anciens identifiants. Aucun rapprochement par nom n’a été effectué. Santé, services et résultats ne figurent pas dans les fiches tant que leurs modules ne sont pas reliés. Les rôles propriétaire et Super Admin ne sont pas provisionnés dans cette base de démonstration.

## Contrôles

- Chromium, Supabase et relais HTTPS Python. Cinq sessions, listes à 390, 768 et 1 440 px, navigation des huit onglets parent, carte imprimable, export Excel filtré, proposition de correction et acceptation par la direction. Les vues vides de l’enseignant et de l’élève non rattachés sont attendues.
- Transaction SQL annulée après vérification. Deux années de la même identité, exclusion du brouillon, changement de niveau, accès positif de l’élève et de l’enseignant affectés, correction par délégation, séparation des sites, archivage et restauration, ajout de champ personnalisé. Le test prépare directement l’état admis pour la deuxième année afin d’isoler le contrôle de réinscription.
- Vérifications de régression Node, classeurs synthétiques arabes et français, comparaison de structures, rendu du logo et de la couleur du certificat.
- Les largeurs de fenêtre ne remplacent pas des essais sur téléphones physiques. Le relais de recette ne valide pas la connexion réseau directe en production. Le pilote charge les fiches autorisées en une requête et nécessite des essais de volumétrie. Les alertes Supabase sur les procédures privilégiées, les tables du schéma privé et la protection des mots de passe restent à examiner avant déploiement.

## Reproduire

Depuis le dépôt, lancer python build.py puis python build_connected.py. Le fichier CONNECTED.json conserve les parcours connectés lors de la génération de la documentation. Lancer node tests.cjs et node tests/connected.cjs. Pour le navigateur, installer Python, Playwright, Chromium et openpyxl. Lancer python tests/referentiel.py CHEMIN_JSON avec les accès de démonstration séparés et éventuellement CHROME pour un exécutable local. Ce scénario écrit une correction fictive sur une fiche existante du parent d’Agdal en 6e A. Utiliser tests/recette41.sql sur le projet de développement après les migrations 007 et 008. Les accès ne sont jamais inclus dans Git ni dans l’archive.
