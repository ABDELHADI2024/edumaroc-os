# EduMaroc OS • Développement

Ouvrir EduMaroc-Assiduite.html pour la simulation V2. Rapport-Chrome.html détaille la recette réelle du 31 décembre 2026 sur le fichier livré. Le test Python est une transcription pour les prochains passages. Son exécution en CI reste à vérifier.

## Rejouer

Depuis la racine, lancer `python build.py` et `node tests.cjs`. Dans un environnement de développement Python, installer `playwright==1.55.0`, puis lancer `python -m playwright install chromium` et `python tests/browser.py`. Le scénario utilise des fenêtres de 390 et 1280 pixels. Les captures produites iront dans evidence/. Le workflow GitHub est prévu pour les changements envoyés sur le dépôt, sous réserve que les Actions soient activées. Il ne synchronise pas automatiquement les nouveaux fichiers de chat.

## Supabase

Projet de développement edumaroc-dev, organisation schools. Le schéma de supabase/demo.sql a été appliqué et vérifié dans edumaroc-dev en région Paris. Il crée un schéma privé, deux organisations, trois sites et dix profils sans connexion. Le site Riad reste vide pour vérifier plus tard les accès entre sites d’un même groupe. Il ne crée ni utilisateurs Auth, ni politique de lecture applicative. Le HTML est toujours local. Prochaine étape : modèle des appartenances, comptes de test, relations familiales, permissions par site et tests de lecture avec sessions séparées. Ne jamais insérer de données réelles ou de clés dans le dépôt.

La progression générale se trouve dans MASTER-BRAIN.md et PROGRESS.md.


## V4.5 · Documents

Consulter [V4.5-DOCUMENTS.md](V4.5-DOCUMENTS.md) pour le périmètre et les règles de sécurité. Ouvrir [V4.5-documents.html](V4.5-documents.html) pour l'interface documentaire autonome. Elle requiert une URL Supabase et une clé publishable/anon saisies par l'administrateur ; aucune clé secrète ne doit être intégrée au HTML.

Le schéma documentaire et le bucket privé `edu-documents` sont créés dans le projet de développement. Avant usage, un administrateur doit créer les appartenances dans `public.edu_doc_memberships` et les liens parent/élève ou enseignant/élève dans `public.edu_doc_student_links`. Sans ces rattachements, l'interface refuse l'accès. Ne pas utiliser de données réelles avant les tests multi-comptes.
