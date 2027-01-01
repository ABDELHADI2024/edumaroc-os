from pathlib import Path
import json
def dump(n,x):Path(n+'.json').write_text(json.dumps(x,ensure_ascii=False,indent=2))
cat={};routes=[];data=[];flows=[];perms=[]
for role,block in zip(['parent','eleve'],Path('modules.txt').read_text().split('---')):
 cat[role]=[]
 lines=['# '+('Parent' if role=='parent' else 'Élève')+' • 40 parcours','Le dossier 0 correspond à Lina, le dossier 1 à Adam. Le numéro est un identifiant de démonstration. Les écrans sont accessibles depuis Plus.']
 for i,l in enumerate(block.strip().splitlines(),1):
  slug,name,g,source,fields,action,key=l.split('|')
  ident=('P' if role=='parent' else 'E')+str(i).zfill(2)
  route='#/'+role+'/{dossier}/'+slug
  cat[role].append(dict(slug=slug,name=name,group=g,source=source,fields=fields,action=action,key=key))
  routes.append(dict(id=ident,role=role,group=g,title=name,route=route,handler=key))
  data.append(dict(id=ident,producteur=source,donnees=fields,destinataire=role,lecture=key))
  flows.append(dict(id=ident,entree=route,action=action,service=source,traitement='local ou contenu exemple',validationServeur=False))
  perms.append(dict(id=ident,profil=role,action=action,portee='Dossier lié et service activé',controleServeur='à réaliser'))
  detail={
  'absence':'A01 ouvre le détail. Le parent saisit le motif et le texte puis joint éventuellement un PDF ou une photo. Un dépôt reste modifiable en attente. Vérifier côté élève la lecture seule. La vie scolaire contrôle le dépôt et peut demander un complément, le refuser ou l’accepter.',
  'homework':'Le parent lit le statut. L’élève marque le travail terminé ou le dépose. La remise rend le travail visible aux deux profils. Une remise de remplacement écrase la précédente dans la démo.',
  'submit':'Sélectionner un devoir, fournir un texte ou un fichier. Un envoi vide doit échouer. Vérifier la mise à jour des deux accueils.',
  'pay':'Sélectionner une facture puis saisir un montant positif inférieur ou égal au solde. Un paiement partiel crée un reçu et réduit le solde. Aucune transaction bancaire.',
  'marks':'Les filtres changent de matière. Les exemples sont supposés publiés. Le futur serveur doit exclure les brouillons et les notes uniquement validées.',
  'report':'Le bulletin peut être imprimé depuis le navigateur. Les trois matières ont le même poids. La version signée et les archives restent à produire.',
  'consent':'Vérifier la décision dans Événements côté élève. La réponse parentale reste réversible dans cette démonstration.',
  'chat':'Choisir le service, écrire un texte non vide, vérifier le fil du profil et du dossier. La livraison au destinataire reste à connecter.',
  'requests':'Choisir un type, renseigner un motif, vérifier la référence et retirer si besoin. Le traitement du secrétariat reste à créer.',
  'track':'Les étapes sont fictives. Aucun capteur GPS connecté.',
  'help':'Le contenu provient de fiches préparées. Aucun modèle IA connecté.',
  'card':'Carte visuelle sans QR actif ni fonction de contrôle.',
  'settings':'Le français est la seule langue disponible. Les préférences de taille et de compteur sont locales. Une réinitialisation concerne les deux profils du dossier.',
  'gallery':'Une seule illustration originale de démonstration. Aucune photo réelle.',
  'offline':'Les contenus sont embarqués dans le HTML. Le navigateur conserve les références favorites localement.'
  }.get(key,'Vérifier le résultat visible de l’action puis changer de dossier. La production des données par le service indiqué appartient à une phase ultérieure.')
  lines.extend(['',f'## {ident} · {name}', '',f'**Chemin** `{route}` · {g}', '',f'- Données affichées ou attendues — {fields}.',f'- Action principale — {action}.',f'- Service à développer en amont — {source}.',f'- Vérification — {detail}'])
 assert len(cat[role])==len(set(x['slug'] for x in cat[role]))==40
 Path(role.upper()+'.md').write_text('\n'.join(lines))

Path('EduMaroc-Assiduite.html').write_text(Path('layout').read_text()+'const catalog='+json.dumps(cat,ensure_ascii=False)+';\n'+Path('app.js').read_text().replace('// ATTENDANCE',Path('attendance.js').read_text())+'\n</script></body></html>')
staff=[
('ENS01','enseignant','appel','Feuille d’appel','Enseignant','Date, heure, groupe affecté, état et minutes','Brouillon ou transmission','Signalement à contrôler'),
('ENS02','enseignant','appel','Correction','Enseignant','Séance transmise, élève et motif','Demander une correction','Décision de la vie scolaire'),
('VS01','surveillance','controle','File de contrôle','Vie scolaire','Période, classe et état','Filtrer et examiner','Dossiers correspondants'),
('VS02','surveillance','controle/{id}','Décision','Vie scolaire','Signalement, version, justificatifs et réponse','Confirmer, accepter, compléter, refuser ou annuler','Historique et mise à jour famille si visible'),
('DIR01','direction','bilan','Bilan','Direction','Période, classe et cumuls','Consulter et exporter les cumuls','CSV des événements confirmés sans commentaires ni pièces')]
for ident,role,slug,title,source,fields,action,result in staff:
 route='#/'+role+'/{dossier}/'+slug
 routes.append(dict(id=ident,role=role,group='Assiduité',title=title,route=route,handler='attendance.js'))
 data.append(dict(id=ident,producteur=source,donnees=fields,destinataire=role,stockage='eduFamilyV2[dossier].school'))
 flows.append(dict(id=ident,entree=route,action=action,service=source,traitement=result,validationServeur=False))
 perms.append(dict(id=ident,profil=role,action=action,portee='Classe fictive sélectionnée',controleServeur='à réaliser'))
for x in flows:
 if x['id'] in ['P04','E20','E21']:x['traitement']='Cycle local partagé documenté dans CIRCUIT-ABSENCES.md'
# Le catalogue connecté est conservé même lors d’une reconstruction du prototype local.
connected=json.loads(Path('CONNECTED.json').read_text())
flows.extend(connected['flows'])
for role,scope in connected['roles'].items():
 ident='REF41-'+role
 routes.append(dict(id=ident,role=role,group='Scolarité',title='Dossier élève',route='Accueil → Élèves et scolarité → Dossier',handler='referentiel.js'))
 data.append(dict(id=ident,producteur='Inscription définitive',donnees=scope,destinataire=role,lecture='edu_referentiel'))
 perms.append(dict(id=ident,profil=role,action='Consulter ou gérer',portee=scope,controleServeur='edu_referentiel'))
for role,scope in connected['familles'].items():
 ident='FAM42-'+role
 title='Ma famille' if role=='parent' else 'Familles et sorties'
 routes.append(dict(id=ident,role=role,group='Familles',title=title,route='Accueil → '+title,handler='familles.js'))
 data.append(dict(id=ident,producteur='Direction',donnees=scope,destinataire=role,lecture='edu_famille'))
 perms.append(dict(id=ident,profil=role,action=title,portee=scope,controleServeur='edu_famille'))
for x in connected['flows']:
 if x['id'] not in ('CFG421','REQ421','SAN44'):continue
 ident=x['id']
 routes.append(dict(id=ident,role=x['role'],group='Établissement',title=x['action'],route=x['entree'],handler='sante.js' if ident=='SAN44' else 'socle.js'))
 data.append(dict(id=ident,producteur=x['role'],donnees=x['traitement'],destinataire=x['role'],lecture=x['service']))
 perms.append(dict(id=ident,profil=x['role'],action=x['action'],portee=x['traitement'],controleServeur=x['service']))
# P24 et E32 conservent leur route locale. L’application connectée utilise le compte Auth.
for ident,role,mode,title in [('P24','parent','docs','Documents de mes enfants'),('E32','eleve','docs','Mes documents'),('DIR45','direction','docs','Documents et archivage'),('DIR46','direction','trans','Transferts'),('P46','parent','trans','Transferts'),('E46','eleve','trans','Transferts'),('DIR47','direction','fusion','Doublons et fusion'),('VS47','surveillance','fusion','Comparaison en lecture'),('DIR48','direction','audit','Qualite des donnees')]:
 scope={'docs':'Site et mandat actif, publication vérifiée pour la famille','trans':'Acteur et étape autorisés, mandat légal pour initier','fusion':'Même site, écriture direction uniquement','audit':'Direction uniquement · lecture des liens, mandats et documents'}[mode]
 for collection,entry in [(routes,dict(role=role,group='Dossiers',title=title,route='Accueil → '+title,handler='dossiers47.js',mode=mode)),(data,dict(producteur='Établissement',donnees=scope,destinataire=role,lecture='edu_dossiers')),(perms,dict(profil=role,action=title,portee=scope,controleServeur='edu_dossiers')),(flows,dict(entree='Accueil → '+title,action=title,traitement=scope,service='edu_dossiers',validationServeur=True))]:
  original=next((a for a in collection if a['id']==ident),None)
  if original is None:collection.append(dict(id=ident,**entry))
  else:original['connecte']=entry
for ident,collection,entry in [
 ('DIR101',routes,dict(role='direction',group='Services',title='Transport, cantine, garderie et activités',route='Accueil → Services',handler='services10.js')),
 ('DIR101',data,dict(producteur='Direction',donnees='Modules activables, offres, capacité, inscriptions et pointages',destinataire='direction',lecture='edu_services')),
 ('DIR101',perms,dict(profil='direction',action='Services',portee='Activation par site, capacité et autorisations de remise',controleServeur='edu_services')),
 ('DIR101',flows,dict(entree='Accueil → Services',action='Services',traitement='Activation, inscription atomique et pointage',service='edu_services',validationServeur=True)),
 ('P101',routes,dict(role='parent',group='Services',title='Services de mes enfants',route='Accueil → Services',handler='services10.js')),
 ('P101',data,dict(producteur='Établissement',donnees='Offres activées et inscriptions de l’enfant',destinataire='parent',lecture='edu_services')),
 ('P101',perms,dict(profil='parent',action='Services de mes enfants',portee='Mandat de gestion actif, accord explicite pour prestation payante',controleServeur='edu_services')),
 ('P101',flows,dict(entree='Accueil → Services',action='Services de mes enfants',traitement='Réservation et consultation',service='edu_services',validationServeur=True)),
 ('E101',routes,dict(role='eleve',group='Services',title='Mes services',route='Accueil → Services',handler='services10.js')),
 ('E101',data,dict(producteur='Établissement',donnees='Ses inscriptions et horaires',destinataire='eleve',lecture='edu_services')),
 ('E101',perms,dict(profil='eleve',action='Mes services',portee='Ses seules inscriptions',controleServeur='edu_services')),
 ('E101',flows,dict(entree='Accueil → Services',action='Mes services',traitement='Consultation des services',service='edu_services',validationServeur=True)),
 ('SA13',routes,dict(role='super_admin',group='Console',title='Console Super Admin',route='Accueil → Console Super Admin',handler='saas13.js')),
 ('SA13',data,dict(producteur='Super Admin',donnees='Clients, sites, abonnements, offres et facturation SaaS simulée',destinataire='super_admin',lecture='edu_saas')),
 ('SA13',perms,dict(profil='super_admin',action='Console Super Admin',portee='Plateforme · aucun accès métier automatique',controleServeur='edu_saas')),
 ('SA13',flows,dict(entree='Accueil → Console Super Admin',action='Console Super Admin',traitement='Clients, établissements et abonnements',service='edu_saas',validationServeur=True)),
 ('DIR12',routes,dict(role='direction',group='Paramétrage',title='Paramétrage et délégations',route='Accueil → Paramétrage et délégations',handler='config12.js')),
 ('DIR12',data,dict(producteur='Direction',donnees='Catalogue de modules, rôles, permissions et identité visuelle',destinataire='direction',lecture='edu_config12')),
 ('DIR12',perms,dict(profil='direction',action='Paramétrage et délégations',portee='Direction du site · refus par défaut et règles de priorité',controleServeur='edu_config12')),
 ('DIR12',flows,dict(entree='Accueil → Paramétrage et délégations',action='Paramétrage et délégations',traitement='Catalogue de modules, rôles et permissions',service='edu_config12',validationServeur=True)),
 ('DIR11',routes,dict(role='direction',group='Personnel',title='Ressources humaines',route='Accueil → Ressources humaines',handler='rh11.js')),
 ('DIR11',data,dict(producteur='Direction',donnees='Personnel, contrats, congés et remplacements du site',destinataire='direction',lecture='edu_rh')),
 ('DIR11',perms,dict(profil='direction',action='Ressources humaines',portee='Direction du site · remplacement borné et révocable',controleServeur='edu_rh')),
 ('DIR11',flows,dict(entree='Accueil → Ressources humaines',action='Ressources humaines',traitement='Personnel, contrats, congés et remplacements',service='edu_rh',validationServeur=True)),
 ('DIR91',routes,dict(role='direction',group='Communication',title='Messages et notifications',route='Accueil → Messages et notifications',handler='communication9.js')),
 ('DIR91',data,dict(producteur='Direction et personnel',donnees='Annonces, messages autorisés et notifications internes',destinataire='direction',lecture='edu_communication')),
 ('DIR91',perms,dict(profil='direction',action='Messages et notifications',portee='Destinataires autorisés du site',controleServeur='edu_communication')),
 ('DIR91',flows,dict(entree='Accueil → Messages et notifications',action='Messages et notifications',traitement='Composition, vérification des droits et remise interne',service='edu_communication',validationServeur=True)),
 ('P91',routes,dict(role='parent',group='Messages',title='Notifications et messages',route='Accueil → Messages et notifications',handler='communication9.js')),
 ('P91',data,dict(producteur='Établissement',donnees='Messages remis et notifications génériques',destinataire='parent',lecture='edu_communication')),
 ('P91',perms,dict(profil='parent',action='Notifications et messages',portee='Destinataire explicitement autorisé',controleServeur='edu_communication')),
 ('P91',flows,dict(entree='Accueil → Messages et notifications',action='Notifications et messages',traitement='Lecture et accusé de lecture',service='edu_communication',validationServeur=True)),
 ('E91',routes,dict(role='eleve',group='Échanges',title='Notifications et messages',route='Accueil → Messages et notifications',handler='communication9.js')),
 ('E91',data,dict(producteur='Établissement',donnees='Messages remis et notifications génériques',destinataire='eleve',lecture='edu_communication')),
 ('E91',perms,dict(profil='eleve',action='Notifications et messages',portee='Destinataire explicitement autorisé',controleServeur='edu_communication')),
 ('E91',flows,dict(entree='Accueil → Messages et notifications',action='Notifications et messages',traitement='Lecture et accusé de lecture',service='edu_communication',validationServeur=True)),
 ('DIR81',routes,dict(role='direction',group='Finance',title='Facturation et encaissement',route='Accueil → Facturation et encaissement',handler='finance8.js')),
 ('DIR81',data,dict(producteur='Finance',donnees='Tarifs, factures, encaissements et mouvements en centimes',destinataire='direction',lecture='edu_finance')),
 ('DIR81',perms,dict(profil='direction',action='Facturation et encaissement',portee='Finance du site, pièces émises immuables',controleServeur='edu_finance')),
 ('DIR81',flows,dict(entree='Accueil → Facturation et encaissement',action='Facturation et encaissement',traitement='Tarifs, factures et encaissements',service='edu_finance',validationServeur=True)),
 ('P81',routes,dict(role='parent',group='Finance',title='Mes factures et soldes',route='Accueil → Facturation et encaissement',handler='finance8.js')),
 ('P81',data,dict(producteur='Finance',donnees='Factures émises au payeur et solde',destinataire='parent',lecture='edu_finance')),
 ('P81',perms,dict(profil='parent',action='Mes factures et soldes',portee='Payeur désigné uniquement, aucune donnée à l’élève',controleServeur='edu_finance')),
 ('P81',flows,dict(entree='Accueil → Facturation et encaissement',action='Mes factures et soldes',traitement='Factures du payeur',service='edu_finance',validationServeur=True)),
 ('DIR71',routes,dict(role='direction',group='Résultats',title='Notes et bulletins',route='Accueil → Notes et bulletins',handler='notes7.js')),
 ('DIR71',data,dict(producteur='Enseignant et direction',donnees='Évaluations, notes normalisées, moyennes et bulletins',destinataire='direction',lecture='edu_notes')),
 ('DIR71',perms,dict(profil='direction',action='Notes et bulletins',portee='Contrôle, verrouillage et publication du site',controleServeur='edu_notes')),
 ('DIR71',flows,dict(entree='Accueil → Notes et bulletins',action='Notes et bulletins',traitement='Évaluations, notes et bulletins',service='edu_notes',validationServeur=True)),
 ('ENS71',routes,dict(role='enseignant',group='Résultats',title='Saisie des notes',route='Accueil → Notes et bulletins',handler='notes7.js')),
 ('ENS71',data,dict(producteur='Enseignant',donnees='Notes et appréciations des classes attribuées',destinataire='enseignant',lecture='edu_notes')),
 ('ENS71',perms,dict(profil='enseignant',action='Saisie des notes',portee='Évaluations non verrouillées de ses classes',controleServeur='edu_notes')),
 ('ENS71',flows,dict(entree='Accueil → Notes et bulletins',action='Saisie des notes',traitement='Notes des classes attribuées',service='edu_notes',validationServeur=True)),
 ('E71',routes,dict(role='eleve',group='Résultats',title='Mes notes publiées',route='Accueil → Notes et bulletins',handler='notes7.js')),
 ('E71',data,dict(producteur='Enseignant',donnees='Notes publiées et bulletin de l’élève',destinataire='eleve',lecture='edu_notes')),
 ('E71',perms,dict(profil='eleve',action='Mes notes publiées',portee='Ses seules notes publiées',controleServeur='edu_notes')),
 ('E71',flows,dict(entree='Accueil → Notes et bulletins',action='Mes notes publiées',traitement='Notes publiées de l’élève',service='edu_notes',validationServeur=True)),
 ('P71',routes,dict(role='parent',group='Scolarité',title='Notes de mes enfants',route='Accueil → Notes et bulletins',handler='notes7.js')),
 ('P71',data,dict(producteur='Enseignant',donnees='Notes publiées et bulletin de l’enfant lié',destinataire='parent',lecture='edu_notes')),
 ('P71',perms,dict(profil='parent',action='Notes de mes enfants',portee='Mandat scolarité actif',controleServeur='edu_notes')),
 ('P71',flows,dict(entree='Accueil → Notes et bulletins',action='Notes de mes enfants',traitement='Notes publiées de l’enfant',service='edu_notes',validationServeur=True)),
 ('DIR61',routes,dict(role='direction',group='Cours',title='Cours et devoirs',route='Accueil → Cours et devoirs',handler='cours6.js')),
 ('DIR61',data,dict(producteur='Enseignant',donnees='Devoirs, remises et corrections du site',destinataire='direction',lecture='edu_cours')),
 ('DIR61',perms,dict(profil='direction',action='Cours et devoirs',portee='Supervision du site',controleServeur='edu_cours')),
 ('DIR61',flows,dict(entree='Accueil → Cours et devoirs',action='Cours et devoirs',traitement='Devoirs, remises et corrections du site',service='edu_cours',validationServeur=True)),
 ('ENS61',routes,dict(role='enseignant',group='Cours',title='Mes cours et devoirs',route='Accueil → Cours et devoirs',handler='cours6.js')),
 ('ENS61',data,dict(producteur='Enseignant',donnees='Consigne, échéance, remises et corrections',destinataire='enseignant',lecture='edu_cours')),
 ('ENS61',perms,dict(profil='enseignant',action='Mes cours et devoirs',portee='Classes attribuées',controleServeur='edu_cours')),
 ('ENS61',flows,dict(entree='Accueil → Cours et devoirs',action='Mes cours et devoirs',traitement='Consigne, échéance, remises et corrections',service='edu_cours',validationServeur=True)),
 ('E61',routes,dict(role='eleve',group='Travail',title='Mes devoirs et remises',route='Accueil → Cours et devoirs',handler='cours6.js')),
 ('E61',data,dict(producteur='Enseignant',donnees='Devoirs publiés, ses remises et corrections diffusées',destinataire='eleve',lecture='edu_cours')),
 ('E61',perms,dict(profil='eleve',action='Mes devoirs et remises',portee='Ses seules remises',controleServeur='edu_cours')),
 ('E61',flows,dict(entree='Accueil → Cours et devoirs',action='Mes devoirs et remises',traitement='Devoirs publiés et ses remises',service='edu_cours',validationServeur=True)),
 ('P61',routes,dict(role='parent',group='Scolarité',title='Devoirs de mes enfants',route='Accueil → Cours et devoirs',handler='cours6.js')),
 ('P61',data,dict(producteur='Enseignant',donnees='Suivi des devoirs et corrections diffusées de l’enfant',destinataire='parent',lecture='edu_cours')),
 ('P61',perms,dict(profil='parent',action='Devoirs de mes enfants',portee='Mandat scolarité actif, aucun dépôt au nom de l’enfant',controleServeur='edu_cours')),
 ('P61',flows,dict(entree='Accueil → Cours et devoirs',action='Devoirs de mes enfants',traitement='Suivi des devoirs de l’enfant',service='edu_cours',validationServeur=True)),
 ('DIR53',routes,dict(role='direction',group='Organisation',title='Planning',route='Accueil → Planning',handler='organisation51.js')),
 ('DIR53',data,dict(producteur='Direction',donnees='Séances, conflits et publications versionnées',destinataire='direction',lecture='edu_planning')),
 ('DIR53',perms,dict(profil='direction',action='Planning',portee='Direction du site · conflits bloquants',controleServeur='edu_planning')),
 ('DIR53',flows,dict(entree='Accueil → Planning',action='Planning',traitement='Séances, conflits et publications versionnées',service='edu_planning',validationServeur=True)),
 ('P53',routes,dict(role='parent',group='Scolarité',title='Emploi du temps publié',route='Accueil → Emploi du temps publié',handler='organisation51.js')),
 ('P53',data,dict(producteur='Direction',donnees='Séances publiées de l’enfant lié',destinataire='parent',lecture='edu_planning')),
 ('P53',perms,dict(profil='parent',action='Emploi du temps publié',portee='Enfant lié, mandat scolarité actif',controleServeur='edu_planning')),
 ('P53',flows,dict(entree='Accueil → Emploi du temps publié',action='Emploi du temps publié',traitement='Séances publiées de l’enfant lié',service='edu_planning',validationServeur=True)),
 ('E53',routes,dict(role='eleve',group='Planning',title='Mon emploi du temps publié',route='Accueil → Mon emploi du temps publié',handler='organisation51.js')),
 ('E53',data,dict(producteur='Direction',donnees='Séances publiées de sa classe',destinataire='eleve',lecture='edu_planning')),
 ('E53',perms,dict(profil='eleve',action='Mon emploi du temps publié',portee='Séances publiées de sa classe uniquement',controleServeur='edu_planning')),
 ('E53',flows,dict(entree='Accueil → Mon emploi du temps publié',action='Mon emploi du temps publié',traitement='Séances publiées de sa classe',service='edu_planning',validationServeur=True)),
 ('DIR52',routes,dict(role='direction',group='Organisation',title='Affectations',route='Accueil → Affectations',handler='organisation51.js')),
 ('DIR52',data,dict(producteur='Direction',donnees='Année, site, niveau, classe, matière, enseignant et volume horaire',destinataire='direction',lecture='edu_affectations')),
 ('DIR52',perms,dict(profil='direction',action='Affectations',portee='Direction du site · référentiels et classe vérifiés',controleServeur='edu_affectations')),
 ('DIR52',flows,dict(entree='Accueil → Affectations',action='Affectations',traitement='Année, site, niveau, classe, matière, enseignant et volume horaire',service='edu_affectations',validationServeur=True))
]:
 if not any(a['id']==ident for a in collection):collection.append(dict(id=ident,**entry))
for collection,entry in [(routes,dict(role='direction',group='Organisation',title='Organisation scolaire',route='Accueil → Organisation scolaire',handler='organisation51.js')),
 (data,dict(producteur='Direction',donnees='Calendriers, référentiels et classes du site · places issues de cycle32',destinataire='direction',lecture='edu_organisation')),
 (perms,dict(profil='direction',action='Organisation scolaire',portee='Direction du site · ajout, renommage, ordre, archivage',controleServeur='edu_organisation')),
 (flows,dict(entree='Accueil → Organisation scolaire',action='Organisation scolaire',traitement='Calendriers, référentiels et classes du site · places issues de cycle32',service='edu_organisation',validationServeur=True))]:
 if not any(a['id']=='DIR51' for a in collection):collection.append(dict(id='DIR51',**entry))
dump('ROUTES',routes);dump('DATA-MAPPING',data);dump('WORKFLOWS',flows);dump('PERMISSIONS',perms)
