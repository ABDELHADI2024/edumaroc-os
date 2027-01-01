# V13 · Super Admin, clients et abonnements · Recette

## Parcours

1. **Super Admin · Console plateforme (SA13)** — crée un client (école indépendante ou groupe) avec identité (logo, couleurs), crée des établissements liés avec code et responsable initial, crée des abonnements (plan, modules, dates, état), consulte le catalogue des offres par pôle et la facturation SaaS simulée, active/suspend des sites.
2. **Aucun accès métier automatique** — le Super Admin n'obtient pas d'accès par défaut aux dossiers, notes, santé, factures familiales ou conversations. Aucun impersonation silencieuse.
3. **Offres par pôle** — scolarité, pédagogie, communication, finance, services, RH, administration avec dépendances, limites et disponibilité. On montre l'effet avant confirmation ; aucun historique n'est effacé lors d'un changement d'offre.
4. **Facturation SaaS distincte de V8** — références, périodes, quotas, échéances, règlements simulés ; aucune opération commerciale réelle.
5. **Assistant d'accueil** — configuration des années, responsables, import Excel, résolution des erreurs, contrôle d'isolement et première connexion (à compléter).

## Limites

- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS** (pas de compte `super_admin` provisionné).
- Export de sortie du client, politique de conservation validée, désactivation réversible non livrés.
