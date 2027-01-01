# V11 · Personnel et ressources humaines · Recette

## Parcours

1. **Direction · Personnel (DIR11)** — crée des personnes (matricule interne, nom, e-mail), contrats (fonction, dates, volume horaire, site), affecte contrats/classes/matières, accorde/refuse les congés et crée/révoque les remplacements avec périmètre de classes limité.
2. **Séparation personne / contrat / permissions** — un remplacement ne donne pas accès à tous les dossiers du titulaire, seulement aux classes du périmètre déclaré.
3. **Congés chevauchants multisite** — contrôlés côté serveur par contrat et site.
4. **Compte employé-parent** — un employé qui est aussi parent garde ses deux profils séparés ; l'accès RH est séparé des accès famille.
5. **Contrat expiré** — l'état passe à `termine` et les accès sont désactivés à la date prévue ; l'historique est conservé.

## Limites

- Migration **écrite, non appliquée** ; navigateur et comptes Auth **NON TESTÉS**.
- Variables de paie, heures complémentaires et export contrôlé vers V8 non livrés.
