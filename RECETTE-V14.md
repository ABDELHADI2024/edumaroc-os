# V14 · Application unique iOS et Android · Recette

## Choix d'intégration (audit)

- **Web connecté préservé** : `EduMaroc-Connecte.html` reste le livrable web ; aucune duplication du produit par client.
- **PWA (Progressive Web App)** choisie comme intégration mobile compatible avec la base existante : `manifest.json`, `service-worker.js`, installation sur Chromium mobile, Safari et émulateurs Android/iOS.
- **Distinction** : application installée (PWA) ≠ binaire de test ≠ publication réelle en boutique. Aucun certificat acheté, aucune publication effectuée.

## Parcours

1. **Accueil neutre** puis connexion et sélection des établissements autorisés. Thème, logo, langue et menu par école (identité visuelle V12).
2. **Sélecteur d'enfant, site et rôle** ; changement de contexte atomique avec purge des données précédentes. Aucune déduction de l'école depuis une adresse e-mail seule.
3. **Parent et Élève prioritaires** : tableau du jour, emploi du temps, présences, cours, devoirs, notes publiées, documents, messages, autorisations, services et factures selon les droits.
4. **Cycle de session** : stockage sécurisé natif, expiration, renouvellement, déconnexion, appareil perdu et révocation. Aucun secret dans le bundle. Hors ligne limité aux données explicitement permises. Aucun cache hors ligne de dossiers médicaux, financiers ou pièces sensibles par défaut.
5. **Envoi différé idempotent** avec état visible, détection de conflit et reprise.

## Limites

- Matrice de tests (Chromium mobile, Safari, WebKit, émulateur Android, simulateur iOS, téléphones physiques, build Android et build iOS) à fournir par le propriétaire ; non exécutée dans cet environnement.
- Contraintes macOS, signature et comptes boutiques identifiées mais non traitées (pas de publication, pas d'achat de certificat).
- Aucun test sur appareil physique réel.
