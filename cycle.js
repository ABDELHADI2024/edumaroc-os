function activationForm(){
 return section('Accès Parent et Élève','<details><summary>Créer ou activer mon compte</summary><p>Utilisez l’adresse indiquée par la direction. Créez le compte une seule fois. Si un courriel de confirmation arrive, confirmez votre adresse puis revenez ici avec le code fourni par l’école.</p>'+form31('activation',input31('email','Adresse e-mail','',true,'email')+'<label>Mot de passe<input required minlength=10 type=password autocomplete=new-password name=password></label>'+input31('activation','Code individuel de l’école','',true)+action31('Créer le compte','creer')+action31('Activer le compte confirmé','activer',false))+'</details>')
}
async function activate32(o,choice){
 let credentials={email:o.email.trim(),password:o.password}
 if(choice==='creer'&&!confirm('Créer le compte et demander une confirmation par e-mail ?'))return
 let auth=await send(choice==='creer'?'/auth/v1/signup':'/auth/v1/token?grant_type=password',credentials,'')
 if(!auth.access_token){notify('Vérifiez votre e-mail puis activez le compte.');return}
 await send('/rest/v1/rpc/edu_activation',{invitation:o.activation.trim()},auth.access_token)
 userId=auth.user.id;token=auth.access_token;await sync();notify('Compte activé')
}
function settings32(){
 let rows=reg.classes.map(h=>line(esc(h.annee+' · '+h.niveau+' · '+h.nom),h.effectif+' / '+h.capacite)).join('')
 let queue=reg.rows.filter(x=>x.cycle.attente).sort((a,b)=>a.cycle.attente.localeCompare(b.cycle.attente))
 return section('Classes et places','<small>Code établissement · '+esc(data.site)+'</small>'+rows+'<details><summary>Créer ou ajuster une classe</summary>'+form31('classe',input31('annee','Année','2027/2028',true)+input31('niveau','Niveau exact du dossier','',true)+input31('nom','Nom de la classe','',true)+'<label>Capacité<input required type=number min=1 max=500 name=capacite></label><p>Reprenez le même nom, niveau et année pour modifier la capacité.</p>'+submit('Enregistrer la classe'))+'</details><details><summary>Liste d’attente · '+queue.length+'</summary>'+queue.map(x=>btn('INS-'+x.id+' · '+esc(x.enfant)+' · '+esc(x.niveau),'jump32('+x.id+')')).join('')+'<p>Après libération d’une place, relancez la confirmation dans l’ordre indiqué.</p></details><details><summary>Recevoir un transfert</summary>'+form31('arrivee',input31('code','Code donné par l’établissement de départ','',true)+submit('Ouvrir le dossier entrant'))+'</details>')
}
function jump32(id){
 if($('search31')){$('search31').value='';$('state31').value='';filter31()}
 document.querySelector('article[data-num="'+id+'"]').scrollIntoView({block:'center'})
}
function select32(x){
 let c=x.cycle
 return '<label>Classe<select name=classe><option value="">Automatique · place disponible</option>'+reg.classes.filter(h=>h.annee===x.annee&&h.niveau===x.niveau).map(h=>'<option value="'+h.id+'" '+((c.souhait||c.classe)===h.id?'selected':'')+'>'+esc(h.nom)+' · '+h.effectif+'/'+h.capacite+'</option>').join('')+'</select></label>'
}
const mad32=n=>Number(n).toLocaleString('fr-MA',{minimumFractionDigits:2})+' MAD'
function cycle32(x){
 let c=x.cycle,e=x.etat,id=x.id
 if(!['verifie','admis','inscrit'].includes(e))return ''
 if(c.sortie)return line('Transféré le',new Date(c.sortie).toLocaleDateString('fr-FR'))
 let s=c.attente?'<p><b>Liste d’attente</b> · '+new Date(c.attente).toLocaleDateString('fr-FR')+'</p>':''
 if(c.matricule)s+=line('Matricule',esc(c.matricule))+line('Classe',esc(c.nom||'À affecter'))
 const amount=(k,t,n)=>'<label>'+t+' (MAD)<input required name="'+k+'" type=number min=0 step=0.01 value="'+n+'"></label>'
 s+='<details><summary>Frais · reste '+mad32(c.frais-c.verse)+'</summary>'+line('Total',mad32(c.frais))+line('Minimum avant inscription',mad32(c.minimum))+line('Versé',mad32(c.verse))+'<p>'+esc(c.conditions)+'</p>'+(c.paiements||[]).map(v=>line(esc(v.reference)+' · '+new Date(v.jour).toLocaleDateString('fr-FR'),mad32(v.montant))).join('')
 if(reg.admin&&e!=='inscrit')s+=form31('tarif',amount('frais','Total',c.frais)+amount('minimum','Minimum',c.minimum)+'<label>Conditions<textarea name=conditions maxlength=800>'+esc(c.conditions)+'</textarea></label>'+submit('Enregistrer les conditions'),id)
 if(reg.admin&&e!=='verifie'&&c.verse<c.frais)s+=form31('versement',amount('montant','Montant reçu','')+input31('reference','Référence du règlement','',true)+submit('Enregistrer le versement'),id)
 s+='</details>'
 if(e!=='verifie')s+=btn('Contrat','print32('+id+',false)')
 if(e==='inscrit'&&c.nom)s+=btn('Certificat','print32('+id+',true)')
 if(!reg.admin)return s
 if(c.attente)s+=form31('retirer',submit('Retirer de la file'),id)
 if(e!=='inscrit')return s
 s+='<details><summary>Affectation et comptes</summary>'+form31('placer',select32(x)+submit('Affecter en classe'),id)
 for(let [role,active] of [['parent',!x.externe],['eleve',c.actif]])s+=active?line(names[role],'Compte associé'):form31('acces','<input type=hidden name=fonction value="'+role+'">'+input31('email','E-mail du profil '+names[role],'',true,'email')+submit('Préparer l’accès '+names[role]),id)
 return s+'</details><details><summary>Transférer vers une autre école</summary><p>Vérifiez l’autorisation de la famille et le code de destination avant partage. L’autre école recevra l’identité, le niveau, le code Massar et les contacts des responsables.</p>'+form31('depart',input31('destination','Code établissement de destination','',true)+submit('Générer le transfert'),id)+'</details>'
}
function print32(id,cert){
 const x=reg.rows.find(r=>r.id===id),c=x.cycle
 const w=window.open('','_blank')
 if(!w)return notify('Autorisez la fenêtre d’impression')
 const titre=cert?'Certificat d’inscription':c.accord?.direction?'Contrat d’inscription signé':'Contrat d’inscription · projet à signer'
 const marque=reg.charte
 const text=cert?'La direction atteste que '+esc(x.enfant)+' est inscrit(e) en '+esc(x.niveau)+' dans la classe '+esc(c.nom)+' pour l’année '+esc(x.annee)+'.':"L’établissement et le responsable signataire conviennent des conditions suivantes pour la scolarisation de l’élève. L’inscription reste soumise à la confirmation de la direction et aux places disponibles."
 w.document.write('<!doctype html><html lang=fr><meta charset=utf-8><title>'+titre+'</title><style>body{max-width:700px;margin:50px auto;font:17px/1.7 system-ui;color:#102443}h1{border-bottom:3px solid ' +marque.couleur+'}footer{margin-top:80px;display:flex;justify-content:space-between}p{white-space:pre-wrap;overflow-wrap:anywhere}</style>'+(marque.logo?'<img alt="Logo" style="display:block;max-height:88px;max-width:210px" src="'+esc(marque.logo)+'">':'')+'<b style="color:'+marque.couleur+'">'+esc(data.nom)+'</b> · INS-'+id+' · '+esc(x.annee)+'<h1>'+titre+'</h1><p>'+text+'</p><p>Élève · '+esc(x.enfant)+'<br>Naissance · '+esc(x.naissance)+'<br>Niveau · '+esc(x.niveau)+'<br>Matricule · '+esc(c.matricule||'En attente')+'</p>'+(cert?'':'<p>Responsables · '+[x.fiche.pere,x.fiche.mere,x.fiche.tuteur].filter(Boolean).map(esc).join(' / ')+'<br>Frais · '+mad32(c.frais)+'<br>Minimum · '+mad32(c.minimum)+'<br>'+esc(c.conditions)+'</p>'+signatures33(c.accord))+'<p>Édité le '+new Date().toLocaleDateString('fr-FR')+' · Démonstration</p><footer><b>Direction et cachet</b>'+(cert?'':'<b>Responsable légal</b>')+'</footer></html>')
 w.document.close()
 const image=w.document.querySelector('img')
 if(image)image.decode().then(()=>w.print()).catch(()=>w.print())
 else w.print()
}
function student32(){
 $('screen').innerHTML=section('Mes inscriptions',reg.rows.map(x=>'<article><b>'+esc(x.enfant)+'</b>'+line('Année',esc(x.annee))+line('Matricule',esc(x.matricule))+line('Classe',esc(x.cloture?clos33[x.cloture]:x.sortie?'Transféré':x.classe||'À affecter'))+'</article>').join('')||'Aucune inscription reliée à ce compte.')
 $('tabs').innerHTML=btn('Accueil',"go('accueil')")+btn('Actualiser','refresh()')
}

const titles32={
 enfant:['nom complet','nom et prénom','الاسم الكامل','الاسم والنسب','الإسم الكامل','nom','النسب','الاسم العائلي'],
 prenom:['prénom','prenom','الاسم الشخصي','الإسم الشخصي'],
 naissance:['date de naissance','né le','تاريخ الازدياد','تاريخ الميلاد'],
 massar:['code massar','code élève','identifiant massar','رمز مسار','رقم مسار','الرقم الوطني للتلميذ','رقم التلميذ'],
 niveau:['niveau','niveau demandé','المستوى','المستوى الدراسي'],
 tel:['téléphone principal','téléphone','الهاتف','رقم الهاتف'],
 pere:['père','nom du père','اسم الأب'],mere:['mère','nom de la mère','اسم الأم'],tuteur:['tuteur','responsable','ولي الأمر','اسم الولي']
}
function title32(v){return String(v).trim().toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/[ _.-]+/g,' ')}
function match32(k,t,h){return [t,...titles32[k]||[]].some(a=>title32(a)===title32(h))}
let header32=1
function headers32(){
 let heads=Object.entries(grid).slice(0,30)
 if(!heads.length)throw Error('Feuille vide')
 const score=r=>Object.values(r).filter(h=>Object.entries({...labels,prenom:'Prénom'}).some(([k,t])=>match32(k,t,h))).length
 header32=+heads.reduce((a,b)=>score(b[1])>score(a[1])?b:a)[0]
 $('mapping').innerHTML='<label>Ligne des titres<select onchange="header32=+this.value;columns32()">'+heads.map(([i,r])=>'<option value="'+i+'" '+(+i===header32?'selected':'')+'>'+i+' · '+esc(Object.values(r).join(' ').slice(0,40))+'</option>').join('')+'</select></label><div id=cols32></div>'
 columns32()
}
function columns32(){
 imports=null;$('review').innerHTML=''
 const cols=Object.entries(grid[header32]||{})
 $('cols32').innerHTML=form31('map','<p>Contrôle préparatoire Massar · Modèle officiel non certifié. Si le nom complet figure dans une seule colonne, ignorez le prénom séparé.</p><label><input type=checkbox name=strictMassar> Exiger un code Massar par ligne</label>'+Object.entries({...labels,prenom:'Prénom séparé'}).map(([k,t])=>'<label>'+t+'<select name="'+k+'"><option value="">Ignorer</option>'+cols.map(([c,h])=>'<option value="'+c+'" '+(match32(k,t,h)?'selected':'')+'>'+c+' · '+esc(h)+'</option>').join('')+'</select></label>').join('')+submit('Vérifier les lignes'))
 $('cols32').onchange=()=>{imports=null;$('review').innerHTML=''}
}
