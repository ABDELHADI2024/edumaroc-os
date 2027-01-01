# V9 · Communication et notifications · Recette

## Parcours Parent et Élève

1. **Parent / Élève · Notifications (P91/E91)** — liste et compteur de non-lus propres au compte Auth ; le contenu est générique (« Nouveau message disponible dans votre espace. »), sans détail médical ni financier sur écran verrouillé.
2. **Accusé de lecture** — `marquer_lu` cible une `cle_evenement` ou toutes les notifications du destinataire ; le changement d'enfant conserve le contexte du compte.
3. **Direction · composition** — `composer` calcule les destinataires autorisés (`destinataires_autorises`) par classe ou fonction, dédupliqués par profil : une fratrie ou un parent lié deux fois ne reçoit qu'un message.
4. **Révocation entre programmation et envoi** — `publier` supprime les destinataires dont le mandat a été retiré, puis crée les notifications avec `unique(destinataire, cle_evenement)` : aucun doublon.
5. **Deux sites** — messages et notifications bornés à `p.site` ou au `destinataire` du compte.

## Limites

- File transactionnelle interne uniquement ; **aucun envoi externe** (courriel, SMS, push) ni facture de fournisseur.
- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
