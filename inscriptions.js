const states31={brouillon:'Brouillon',envoye:'À contrôler',complement:'À compléter',verifie:'Vérifié',admis:'Admis',refuse:'Refusé',inscrit:'Inscrit'}
const groups=[
 ['Élève',{enfant:'Nom complet',naissance:'Date de naissance',lieu:'Lieu de naissance',nationalite:'Nationalité',massar:'Code Massar',niveau:'Niveau demandé',ancienne:'Ancienne école',adresse:'Adresse'}],
 ['Famille',{pere:'Père',telpere:'Téléphone du père',mere:'Mère',telmere:'Téléphone de la mère',tuteur:'Tuteur ou tutrice',lien:'Lien avec l’enfant',tel:'Téléphone principal',email:'Adresse e-mail',urgence:'Contact en cas d’urgence'}]]
const labels=Object.assign({},...groups.map(g=>g[1]))
let reg,invitation,imports
function resetIns(){reg=invitation=imports=files=grid=sheets=null}
const action31=(title,value,main=true)=>'<button class="'+(main?'primary':'')+'" value="'+value+'">'+title+'</button>'
const form31=(op,body,id='')=>'<form class=ins data-action="'+op+'" data-id="'+id+'">'+body+'</form>'
const input31=(name,title,value='',required=false,type='text')=>'<label>'+esc(title)+(required?' *':'')+'<input name="'+name+'" type="'+type+'" '+(required?'required ':'')+'maxlength=100 value="'+esc(value)+'"></label>'
function dossier(x={},rel=false){
 let f=x.fiche||{},rules=x.id?x:reg
 const inputs=groups.map(([title,fields],i)=>'<fieldset><legend>'+title+'</legend>'+(i?'<small>Renseignez au moins un parent ou tuteur.</small>':'')+Object.entries(fields).map(([k,t])=>input31(k,t,f[k],['enfant','naissance','niveau','tel'].includes(k),k=='naissance'?'date':k=='email'?'email':k.startsWith('tel')?'tel':'text')).join('')+'</fieldset>').join('')
 return form31(invitation?'invite':'fiche',inputs+(rules.champs.length?'<fieldset><legend>Fiche complémentaire</legend>'+rules.champs.map((t,i)=>input31('extra'+i,t,f['extra'+i])).join('')+'</fieldset>':'')+
 (rules.pieces.length?'<p>À fournir après la création du dossier'+(invitation?' auprès du secrétariat':'')+' · '+rules.pieces.map(esc).join(', ')+'</p>':'')+
 (rel?'<input type=hidden name=frere value="'+rel+'">':'')+
 (!invitation&&!reg.agent?action31('Enregistrer le brouillon','brouillon',false):'')+action31('Envoyer la demande','envoye'),x.id)
}
function config31(){
 return section('Mon établissement','<details><summary>Paramétrer les prochaines inscriptions</summary>'+form31('config',
 '<label>Déléguer le secrétariat<select name=agent><option value="">Direction uniquement</option>'+reg.agents.map(a=>'<option value="'+esc(a.id)+'" '+(reg.delegue===a.id?'selected':'')+'>'+esc(a.nom)+' · '+esc(a.id)+'</option>').join('')+'</select></label><small>Le délégué peut voir les dossiers transmis, inviter, importer et vérifier les pièces.</small>'+
 ['champs','pieces'].map((k,i)=>'<label>'+(i?'Pièces obligatoires':'Champs supplémentaires')+' · un par ligne<textarea name="'+k+'" rows=3>'+esc(reg[k].join('\n'))+'</textarea></label>').join('')+submit('Enregistrer les règles'))+'</details>')
}
function card31(x){
 const {id,etat:e,fiche:f}=x,staff=reg.agent,edit=staff?x.externe&&['envoye','complement'].includes(e):['brouillon','complement'].includes(e)
 let body='<small>INS-'+id+' · '+esc(x.annee)+' · '+esc(x.niveau)+' · '+esc(x.naissance)+'</small>'
 if(x.cloture)return '<article data-num="'+id+'"><div class=row><b>'+esc(x.enfant)+'</b><i>'+clos33[x.cloture]+'</i></div>'+body+line('Clôture',date33(x.cycle.sortie))+line('Paiements conservés',mad32(x.cycle.verse))+actions33(x)+'</article>'
 body+=cycle32(x)+actions33(x)
 if(x.motif)body+=line('Message',esc(x.motif))
 let details=Object.entries(labels).map(([k,t])=>f[k]?line(t,esc(f[k])):'').join('')+x.champs.map((t,i)=>line(esc(t),esc(f['extra'+i]||'—'))).join('')
 body+='<details><summary>Fiche et historique</summary>'+details+(x.journal||[]).map(j=>line(new Date(j.date).toLocaleDateString('fr-FR'),states31[j.etat]+' '+esc(j.motif))).join('')+'</details>'
 if(edit)body+='<details '+(staff?'':'open')+'><summary>Modifier la fiche</summary>'+dossier(x)+'</details>'
 let missing=false
 x.pieces.forEach((t,i)=>{
  let doc=x.documents?.[i+1]
  const delai=x.cycle.delais?.[i+1]?.fin
  if(!doc&&(!delai||delai<new Date().toISOString().slice(0,10)))missing=true
  body+='<div class=line><b>'+esc(t)+'</b> · '+(doc?btn('Télécharger','getDoc('+id+','+(i+1)+')'):'Manquant'+(delai?' · délai au '+esc(delai):''))+
   (!doc&&reg.admin&&['envoye','verifie','admis','inscrit'].includes(e)?'<details><summary>Accorder un délai</summary>'+form31('delai',input31('echeance','Date limite','',true,'date')+input31('raison','Justification','',true)+action31('Accorder le délai',i+1),id)+'</details>':'')+
   ((!doc&&delai)||(staff?['envoye','complement','admis']:['brouillon','complement','envoye']).includes(e)?form31('depot','<label>PDF, JPG ou PNG · 5 Mo<input required type=file name=file accept="application/pdf,image/jpeg,image/png"></label>'+action31(doc?'Remplacer':'Déposer',i+1,false),id):'')+'</div>'
 })
 if(staff){
  let ops=e=='envoye'?[...(!missing&&f.enfant?[['verifie','Valider le contrôle']]:[]),['complement','Demander un complément']]:e=='verifie'&&reg.admin?[['admis','Admettre'],['refuse','Refuser'],['complement','Demander un complément']]:e=='admis'&&reg.admin?[f.enfant?['inscrit','Confirmer l’inscription définitive']:['complement','Demander la fiche complète']]:[]
  if(ops.length)body+=form31('decision',(e==='admis'&&f.enfant?select32(x):'')+'<label>Décision<select name=decision>'+ops.map(([v,t])=>'<option value="'+v+'">'+t+'</option>').join('')+'</select></label><label>Motif ou message<textarea maxlength=500 name=motif></textarea></label>'+submit('Valider la décision'),id)
 }
 if(e=='inscrit'&&!x.cycle.sortie&&(!staff||x.externe)&&!reg.rows.some(r=>r.origine==id))body+=form31('renouveler',input31('niveau','Niveau de la prochaine rentrée','',true)+submit('Préparer la réinscription'),id)
 if(!staff&&f.tel){
  let family=Object.fromEntries(Object.keys(groups[1][1]).concat('adresse').map(k=>[k,f[k]]))
  body+='<details><summary>Ajouter un frère ou une sœur</summary>'+dossier({fiche:family},id)+'</details>'
 }
 return '<article data-num="'+id+'" data-state="'+e+'"><div class=row><b>'+esc(x.enfant)+'</b><i>'+states31[e]+'</i></div>'+body+'</article>'
}
async function admissions(op='lire',payload={}){
 const stamp=session,next=await send('/rest/v1/rpc/edu_inscription',{op,payload})
 if(stamp!==session)return
 reg=next;view='inscriptions';dirty=false;epoch++;imports=null
 if(reg.eleve)return student32()
 $('screen').innerHTML='<h1>Préinscriptions</h1>'+section(esc(data.nom),'Rentrée 2027 / 2028 · Données fictives uniquement<p>'+(reg.agent?'Contrôlez les pièces avant la décision de la direction.':'Suivez chaque enfant séparément. L’admission précède l’inscription définitive.')+'</p>','hero')+
 (reg.cle?section('Code à remettre en privé','<p>Valable 72 heures. Copiez-le avant de quitter la page.</p><code>'+esc(reg.cle)+'</code>'):'')+(reg.admin?charte33()+settings32()+config31():'')+(reg.agent?section('Nouvelles familles','<details><summary>Saisir un dossier au secrétariat</summary>'+dossier()+'</details>'+form31('inviter',submit('Créer un code d’invitation'))+(reg.code?'<p>Code à transmettre en privé, valable 72 h pour un seul dossier. Copiez-le avant de quitter cet écran.</p><code>'+esc(reg.code)+'</code>':'')+excelPanel()+comparePanel33()):section('Nouvelle demande','<details '+(!reg.rows.length?'open':'')+'><summary>Ajouter un enfant</summary>'+dossier()+'</details>'))+
 '<h2>Dossiers · '+reg.rows.length+'</h2>'+filters31()+reg.rows.map(card31).join('')
 $('tabs').innerHTML=btn('Accueil',"go('accueil')")+btn('Préinscriptions','refresh()','primary')
 window.scrollTo(0,0)
 if(op!='lire'){let row=reg.rows.find(x=>x.id===payload.id);if(row&&!reg.cle)jump32(row.id);notify(row?.cycle.attente?'Dossier en liste d’attente':'Enregistré')}
}
async function submitIns(form,o,choice){
 const op=form.dataset.action,id=+form.dataset.id,x=reg?.rows?.find(r=>r.id==id),base=x?{id,version:x.version}:{}
 if(['charte','signer','contresigner','desistement','clore','derogation','resilier'].includes(op))return special33(op,o,base)
 if(op=='delai'){
  await send('/rest/v1/rpc/edu_delai',{dossier_id:id,revision:x.version,numero:+choice,...o})
  await admissions();jump32(id);notify('Délai enregistré');return
 }
 if(op=='activation')return activate32(o,choice)
 if(op=='ouvrir'){
  const code=o.code.trim()
  let rules=await send('/rest/v1/rpc/edu_invitation',{code_invite:code},'')
  invitation=code;reg=rules
  $('screen').innerHTML=section(esc(reg.nom),'Préinscription 2027 / 2028 · Test fictif uniquement'+dossier()+btn('Retour','login()'))
  window.scrollTo(0,0);return
 }
 if(op=='invite'){
  const r=await send('/rest/v1/rpc/edu_invitation',{code_invite:invitation,fiche:o},'')
  resetIns();$('screen').innerHTML=section('Demande reçue · INS-'+r.id,'Conservez cette référence et contactez le secrétariat pour les pièces et le suivi.'+btn('Retour','login()'));return
 }
 if(op=='config')return admissions(op,{agent:o.agent,champs:o.champs.split('\n'),pieces:o.pieces.split('\n')})
 if(op=='fiche'&&reg.agent&&!id){
  if(confirm('Ajouter cette candidature à la liste des dossiers à contrôler ?'))return admissions('import',{rows:[o]})
  return
 }
 if(op=='fiche'){
  const frere=o.frere;delete o.frere
  if(choice=='envoye'&&!confirm('Envoyer le dossier au secrétariat ?'))return
  return admissions(choice||'brouillon',{...base,frere,fiche:o})
 }
 if(op=='decision'){
  if(confirm('Confirmer cette décision ?'))return admissions(o.decision,{...base,motif:o.motif,classe:o.classe})
  return
 }
 if(op=='depot'){
  const ext={'application/pdf':'pdf','image/png':'png','image/jpeg':'jpg'}[o.file.type]
  if(!ext||!o.file.size||o.file.size>5242880)throw Error('Fichier non conforme')
  await docRequest(id+'/'+choice+'/'+crypto.randomUUID()+'.'+ext,o.file)
  await admissions();notify('Pièce déposée');return
 }
 if(op=='comparer')return compare33(o)
 if(op=='map')return previewRows(o)
 if(op=='import'){
  if(!imports?.length||!confirm('Enregistrer toutes les lignes contrôlées ?'))return
  return admissions('import',{rows:imports})
 }
 return admissions(op,{...base,...o})
}
async function docRequest(path,file){
 const res=await fetch(cfg.url+'/storage/v1/object/'+(file?'':'authenticated/')+'edu-inscriptions/'+path,{method:file?'POST':'GET',headers:{apikey:cfg.key,Authorization:'Bearer '+token,...(file?{'Content-Type':file.type}:{})},body:file,cache:'no-store'})
 if(!res.ok)throw Error('Impossible de transférer la pièce')
 return res.blob()
}
function getDoc(id,i){run(async()=>{
 let path=reg.rows.find(x=>x.id===id).documents[i]
 let a=document.createElement('a')
 a.href=URL.createObjectURL(await docRequest(path));a.download='INS-'+id+'-'+i+'.'+path.split('.').pop()
 a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000)
})}
function filters31(){
 if(reg.rows.length<2)return ''
 return '<label>Rechercher<input id=search31 placeholder="Nom, référence, Massar ou année" oninput="filter31()"></label><label>État<select id=state31 onchange="filter31()"><option value="">Tous</option>'+Object.entries({...states31,...clos33}).map(([v,t])=>'<option value="'+v+'">'+t+'</option>').join('')+'</select></label><small id=count31></small>'
}
function filter31(){
 let n=0
 for(let x of reg.rows){
  const match=(!$('state31').value||$('state31').value===(x.cloture||x.etat))&&['INS-'+x.id,x.enfant,x.fiche.massar,x.annee].join(' ').toLowerCase().includes($('search31').value.toLowerCase().trim())
  document.querySelector('article[data-num="'+x.id+'"]').hidden=!match
  if(match)n++
 }
 $('count31').textContent=n+' dossier(s) affiché(s)'
}
function excelPanel(){
 return '<details><summary>Excel · Importer ou exporter</summary><p>Classeur XLSX, titres sur la première ligne. Maximum 200 enfants. La colonne Massar est facultative.</p>'+btn('Modèle vierge','export31(false)')+btn('Exporter les dossiers','export31(true)')+'<label>Ouvrir un classeur<input type=file accept=".xlsx" onchange="load31(this.files[0])"></label><div id=book></div><div id=mapping></div><div id=review></div></details>'
}
function export31(full){
 const rows=[Object.values(labels)]
 if(full)for(let x of reg.rows)rows.push(Object.keys(labels).map(k=>x[k]||x.fiche[k]||''))
 download(workbook(rows),full?'Fiches-eleves':'Modele-inscriptions')
}
function load31(file){run(async()=>{
 imports=null;$('review').innerHTML=$('mapping').innerHTML=$('book').innerHTML=''
 if(!file||file.size>5000000)throw Error('Classeur limité à 5 Mo')
 readBook(await unpack(await file.arrayBuffer()))
 $('book').innerHTML='<label>Feuille<select onchange="map31(+this.value)">'+sheets.map((x,i)=>'<option value="'+i+'">'+esc(x[1])+'</option>').join('')+'</select></label>'
 map31(0)
})}
function map31(idx){
 imports=null;$('review').innerHTML=''
 readSheet(sheets[idx][0])
 headers32()
}
function previewRows(o){
 const strict=!!o.strictMassar
 delete o.strictMassar
 const codes=new Set(reg.rows.filter(x=>x.annee==='2027/2028'&&x.fiche.massar).map(x=>x.fiche.massar.trim().toUpperCase()))
 const list=Object.entries(grid).filter(([i,r])=>i>header32&&Object.values(r).some(v=>v.trim()))
 const selected=Object.values(o).filter(Boolean)
 if(new Set(selected).size!==selected.length)throw Error('Une colonne ne peut être associée à deux champs')
 if(!list.length||list.length>200)throw Error('Sélectionnez entre 1 et 200 lignes')
 const seen=new Set(),rows=[]
 let ok=true
 $('review').innerHTML=list.map(([i,r])=>{
  const x=Object.fromEntries(Object.entries(o).map(([k,c])=>[k,(r[c]||'').trim()]))
  if(/^\d{5}$/.test(x.naissance))x.naissance=new Date((+x.naissance-25569)*86400000).toISOString().slice(0,10)
  x.naissance=x.naissance.replace(/^(\d\d)\/(\d\d)\/(\d{4})$/,'$3-$2-$1')
  x.enfant=[x.enfant,x.prenom].filter(Boolean).join(' ')
  delete x.prenom
  x.massar=x.massar.toUpperCase()
  const issue=strict&&!x.massar?'Code Massar absent':x.massar&&codes.has(x.massar)?'Code Massar en double':x.massar&&(/\s/.test(x.massar)||x.massar==='#FORMULE')?'Code à vérifier':''
  if(x.massar)codes.add(x.massar)
  const key=[x.enfant.toLowerCase(),x.naissance,x.tel].join('|')
  const iso=Date.parse(x.naissance)
  const invalid=!Number.isFinite(iso)||new Date(iso).toISOString().slice(0,10)!==x.naissance||x.naissance<'2000-01-01'||iso>Date.now()||!/^([+0-9 ()-]{8,22})$/.test(x.tel)
  const err=issue?issue:seen.has(key)?'Doublon':invalid||!x.enfant||!x.niveau||!/^\d{4}-\d\d-\d\d$/.test(x.naissance)||!x.tel||!(x.pere||x.mere||x.tuteur)||Object.values(x).includes('#FORMULE')?'Vérifier les données':''
  seen.add(key);rows.push(x);if(err)ok=false
  return line('Ligne '+i,esc([x.enfant,x.massar,x.niveau,x.naissance,x.tel,err||'OK'].join(' · ')))
 }).join('')+(ok?form31('import',submit('Importer '+rows.length+' dossier(s)')):'Corrigez le classeur ou la correspondance.')
 imports=ok?rows:null
}
login()
