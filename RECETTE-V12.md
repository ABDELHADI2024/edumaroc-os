# V12 · Paramétrage, permissions et délégations avancées · Recette

## Parcours

1. **Direction · Paramétrage (DIR12)** — active/désactive les modules par pôle et site dans le plafond de l'abonnement ; crée, duplique, renomme, attribue, date, suspendre, révoque des rôles locaux.
2. **Permissions granulaires** — consulter, créer, modifier, valider, publier, exporter, annuler, supprimer, déléguer sur portées : établissement, classe, matière, enfant, équipe, année, période. Rôle de base + mandat temporaire distinct.
3. **Refus par défaut** — aucune permission n'est déduite d'un intitulé ; l'auto-élévation, l'attribution de droits non délégables et la perte du dernier administrateur valide sont bloquées.
4. **Éditeur de champs et formulaires** — libellés, traductions, modèles de documents, listes, statuts, conditions ; validation côté serveur, pas de code libre.
5. **Identité visuelle** — logo, couleurs, langue, format matricule, numérotation facture par site, avec héritage explicite depuis le groupe.

## Limites

- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
- Simulation des droits effectifs, multi-étapes et extensions métier via contrats non livrés.
