# EduMaroc OS • Développement

Ouvrir EduMaroc-Connecte.html pour le circuit des absences connecté à edumaroc-dev. Les profils de test sont fournis séparément. Voir RECETTE-V21.md. Ouvrir EduMaroc-Assiduite.html pour la simulation V2. Rapport-Chrome.html détaille la recette réelle du 31 décembre 2026 sur le fichier livré. Le test Python est une transcription pour les prochains passages. Son exécution en CI reste à vérifier.

## Rejouer

Depuis la racine, lancer `python build.py` et `node tests.cjs`. Dans un environnement de développement Python, installer `playwright==1.55.0`, puis lancer `python -m playwright install chromium` et `python tests/browser.py`. Le scénario utilise des fenêtres de 390 et 1280 pixels. Les captures produites iront dans evidence/. Le workflow GitHub est prévu pour les changements envoyés sur le dépôt, sous réserve que les Actions soient activées. Il ne synchronise pas automatiquement les nouveaux fichiers de chat.

## V2.1 connectée

Lancer python build_connected.py puis node tests/connected.cjs. La clé de supabase/config.json est exclusivement la clé publiable du projet. Aucune clé serveur ou donnée de connexion ne doit être ajoutée au dépôt.

Le schéma de départ est défini dans supabase/demo.sql et le circuit connecté dans supabase/migrations. Les identités Auth fictives et leurs rattachements ont été provisionnés séparément. Ces scripts ne recréent pas les identifiants. Utiliser uniquement des données fictives. Le site Riad reste vide. L’application connectée couvre uniquement les absences et les retards. Les autres modules de la V2 restent autonomes.
