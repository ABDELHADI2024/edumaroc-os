# V6 · Cours, devoirs, remises et corrections · Recette

## Parcours Parent et Élève

1. **Élève · À faire / Rendus** (E61) — lit les devoirs `publie` de sa classe et ses seules remises (`x.identite=ident` et `x.auteur=p.id`). Aucune copie d'un autre élève n'est requêtable.
2. **Élève · remise** — `remettre` exige une clé `cle` d'idempotence (UUID généré au chargement du formulaire) : une perte de réseau suivie d'une nouvelle tentative renvoie `{deja:true}` sans créer de second dépôt. Le nombre de tentatives et l'échéance+tolérance sont contrôlés côté serveur.
3. **Parent · suivi** (P61) — consulte les devoirs et les corrections uniquement après diffusion (`publie`), sous mandat `scolarite` actif. Aucun bouton de dépôt au nom de l'enfant ; les commentaires privés ne sont jamais renvoyés.
4. **Enseignant · publication et correction** (ENS61) — crée un brouillon, publie avec vérification de version, corrige avec commentaire privé et commentaire public diffusé seulement si `diffuser='on'`.
5. **Direction · supervision** (DIR61) — lit les devoirs du site, sans accès aux commentaires privés non diffusés dans le payload famille.

## Limites

- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
- Pièces jointes Storage, bibliothèque par matière, aperçu Élève avant publication et file de notifications V9 : non livrés dans cette tranche.
