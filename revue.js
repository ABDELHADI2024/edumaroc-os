// Contrôles de saisie partagés par les nouvelles pages connectées.
const routes15={organisation:page51,affectations:page52,planning:page53,cours:page6,notes:page7,finance:page8,communication:page9,services:page10,rh:page11,config:page12,saas:page13}
let contexte15={eleves:[],classes:[]}, enfant15=''
const row15=(a,b)=>line(esc(a),esc(b))
const select15=(name,label,rows,caption=x=>x.nom,optional=false)=>'<label>'+label+'<select '+(optional?'':'required')+' name="'+name+'"><option value="">Choisir</option>'+rows.map(a=>'<option value="'+esc(a.id)+'">'+esc(caption(a))+'</option>').join('')+'</select></label>'
const task15=(label,op,fields='')=>formOrg51(fields+motif51,action31(label,op))
const field15=(name,label,type='text')=>'<label>'+label+'<input required type="'+type+'" name="'+name+'"></label>'
const ref15=x=>hidden421('ref',x.id)+hidden421('version',x.version||1)
function planningHome15(){
 const visible=m=>!contexte15.disponibles||contexte15.disponibles.includes(m)
 const planning=visible('planning')&&['direction','enseignant','parent','eleve'].includes(data.role)?btn('Mon planning','run(()=>page53())','primary'):''
 const affectations=visible('affectations')&&data.role==='direction'?btn('Affectations','run(()=>page52())'):''
 return planning||affectations?section('Emploi du temps',planning+affectations):''

}
function complete15(r){
 const admin=data.role==='direction',family=['parent','eleve'].includes(data.role),staff=['direction','enseignant'].includes(data.role)
 const target=$('screen'),extra=(title,body)=>target.insertAdjacentHTML('beforeend',section(title,body))
 const pupils=contexte15.eleves||[],classes=contexte15.classes||[]
 if(family&&['planning','cours','notes'].includes(view)&&pupils.length){
  const bar=document.createElement('div')
  bar.innerHTML=select15('choix','Élève',pupils,x=>x.nom+' · '+x.annee)
  const sel=bar.querySelector('select')
  sel.value=enfant15
  sel.onchange=()=>{if(sel.value){enfant15=sel.value;refresh()}}
  target.querySelector('h1')?.after(bar)
 }
 if(view==='notes'){
  if(admin)extra('Créer une évaluation',task15('Créer en brouillon','creer_evaluation',select15('classe','Classe',classes)+field15('matiere_code','Code matière')+field15('periode','Période')+field15('date','Date','date')+'<label>Barème<input required type=number min=1 name=bareme value=20></label><label>Coefficient<input required type=number step=0.01 min=0 name=coefficient value=1></label>'))
  if(staff)for(const e of r.evaluations||[]){
   const step={brouillon:['Valider','valider'],valide:['Verrouiller','verrouiller'],verrouille:['Publier','publier_evaluation']}[e.etat]
   if(!e.publie&&step&&(admin||e.etat!=='verrouille'))extra('Évaluation '+e.id+' · '+esc(e.matiere_code),task15(...step,ref15(e)))
  }
 }
 if(view==='communication')for(const m of r.brouillons||[])extra('Brouillon · '+esc(m.objet),task15('Publier ce message','publier',ref15(m)))
 if(view==='finance'&&admin){
  for(const f of r.factures||[])if(f.solde_cents>0)extra('Avoir · '+esc(f.reference),task15('Créer un avoir','avoir',ref15(f)+field15('reference','Référence de l’avoir')+field15('montant_cents','Montant en centimes','number')))
  const pupil=target.querySelector('input[name=identite]')
  if(pupil)pupil.closest('label').insertAdjacentHTML('afterend','<label>Responsable financier<select name=payeur></select></label>')
 }
 if(view==='services'){
  if(admin)extra('Nouvelle offre',task15('Créer l’offre','creer_offre',select15('module','Service',Object.entries(modules10).map(([id,nom])=>({id,nom})))+field15('code','Code')+field15('libelle','Libellé')+field15('capacite','Places','number')+field15('tarif_cents','Tarif en centimes','number')))
  if(admin||data.role==='parent')for(const i of r.inscriptions||[])if(i.etat!=='annule')extra('Inscription '+i.id+' · '+esc(i.module),task15('Annuler l’inscription','annuler',ref15(i)))
  if(!admin&&data.role!=='parent')target.querySelectorAll('button[value=inscrire]').forEach(b=>b.form.remove())
 }
 if(view==='rh'&&admin){
  extra('Ajouter un collaborateur',task15('Créer la fiche','creer_personne',field15('nom','Nom')+field15('matricule_interne','Matricule')+'<label>Profil local facultatif<input name=profil></label>'))
  extra('Nouveau contrat',task15('Créer le contrat','creer_contrat',select15('ref','Collaborateur',r.personnes||[])+select15('fonction','Fonction',['enseignant','surveillance','secretariat','direction','employe'].map(id=>({id,nom:id})))+field15('debut','Début','date')+field15('volume_horaire','Heures','number')))
  for(const c of r.contrats||[])if(c.etat==='actif')extra('Contrat '+c.id,task15('Suspendre','suspendre_contrat',ref15(c)))
 }
 if(view==='config')for(const a of r.roles||[])extra('Rôle · '+esc(a.nom),task15('Suspendre ce rôle','suspendre_role',ref15(a)))
 if(view==='saas')for(const a of r.sites||[])extra(esc(a.nom),task15('Désigner la direction','creer_responsable',ref15(a)+field15('responsable_initial','Identifiant de la direction du site'))+task15(a.actif&&(r.activation||[]).some(z=>z.site===a.id&&z.actif)?'Suspendre le site':'Activer le site',a.actif&&(r.activation||[]).some(z=>z.site===a.id&&z.actif)?'suspendre_site':'activer_site',ref15(a)))
 for(const f of target.querySelectorAll('form.org51')){
  f.classList.add('ins')
  const replace=(key,list,caption)=>{
   let el=f.querySelector('input:not([type=hidden])[name="'+key+'"]')
   if(!el)return
   let select=document.createElement('select');select.name=key;select.required=el.required
   select.add(new Option('Choisir',''))
   for(const x of list)select.add(new Option(caption(x),x.id))
   el.replaceWith(select);return select
  }
  for(const key of ['enfant','identite']){
   const child=replace(key,pupils,x=>x.nom+' · '+x.annee)
   if(child)child.onchange=()=>{
    const a=pupils.find(x=>String(x.id)===child.value),pay=f.elements.payeur
    if(a&&f.elements.annee)f.elements.annee.value=a.annee
    if(pay){pay.replaceChildren(new Option('Sans payeur lié',''));for(const x of a?.payeur||[])pay.add(new Option(x.nom,x.id))}
   }
  }
  if(view==='notes')replace('ref',r.evaluations.filter(x=>!x.publie&&x.etat==='brouillon'),x=>x.id+' · '+x.matiere_code+' · '+x.periode)
  if(view==='cours')replace('ref',r.remises||[],x=>'Remise '+x.id+' · devoir '+x.devoir)
  if(view==='config')replace('ref',r.roles||[],x=>x.nom)
  if(view==='saas')replace('client',r.clients||[],x=>x.nom)
  if(view==='communication')replace('classe',classes,x=>x.annee+' · '+x.nom)
  if(view==='affectations'&&f.elements.classe){
   const cl=f.elements.classe
   cl.onchange=()=>{const c=classes.find(c=>String(c.id)===cl.value);if(c){f.elements.niveau.value=c.niveau;f.elements.annee.value=c.annee}}
   cl.onchange()
  }
 }
}

async function provision152(op,o){
 if(op==='inviter152'){
  const r=await send('/functions/v1/inviter-responsable',{site:o.site,email:o.email})
  notify('Invitation envoyée');return r
 }
 return send('/rest/v1/rpc/edu_provisionner152',{op,payload:o})
}
