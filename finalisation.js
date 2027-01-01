const clos33={desistement:'Désistement',annulation:'Inscription annulée',abandon:'Abandon'}
const mots33={...clos33,derogation:'Dérogation',signer:'Signature parent',contresigner:'Signature direction',resilier:'Retrait du contrat',classe:'Classe',config:'Configuration',charte:'Documents',tarif:'Tarif',versement:'Règlement',placer:'Affectation',inscrit:'Confirmation demandée',envoye:'Envoi',admis:'Admission',verifie:'Contrôle',acces:'Invitation compte',brouillon:'Brouillon',arrivee:'Transfert reçu',depart:'Transfert émis',renouveler:'Réinscription'}
const date33=d=>new Date(d).toLocaleString('fr-FR',{timeZone:'Africa/Casablanca'})
function historique33(list){
 return (list||[]).map(x=>'<p><b>'+esc(mots33[x.action]||x.action)+'</b> '+(x.dossier?'· INS-'+x.dossier:'')+'<small>'+date33(x.instant||x.date)+' · '+esc(x.acteur)+'</small>'+Object.entries(x.details||{}).filter(([,v])=>v!=null).map(([k,v])=>esc(k)+' · '+esc(v===true?'oui':v===false?'non':v)).join('<br>')+'</p>').join('')||'Aucune intervention enregistrée.'
}
function charte33(){
 const c=reg.charte
 return section('Personnalisation','<details><summary>Documents et matricules</summary>'+form31('charte',(c.logo?'<img alt="Logo actuel" width=80 src="'+esc(c.logo)+'"><label><input type=checkbox name=effacer> Supprimer le logo</label>':'')+'<label>Logo PNG ou JPG<input type=file name=image accept="image/png,image/jpeg"></label><label>Couleur des documents<input name=couleur type=color value="'+esc(c.couleur)+'"></label><label>Préfixe<input required name=prefixe pattern="[A-Z0-9\\-]{1,15}" value="'+esc(c.prefixe||data.site.toUpperCase())+'"></label><label>Nombre minimal de chiffres<input type=number min=2 max=10 required name=largeur value="'+c.largeur+'"></label><label>Prochain numéro<input type=number required name=prochain min="'+reg.prochain+'" max=9999999999 value="'+reg.prochain+'"></label><small>Les matricules existants sont conservés. Les numéros déjà utilisés sont ignorés.</small>'+submit('Enregistrer la personnalisation'))+'</details><details><summary>Journal de la direction · 150 dernières actions</summary>'+historique33(reg.historique)+'</details>')
}
async function logo33(file){
 if(!['image/jpeg','image/png'].includes(file.type)||file.size>3000000)throw Error('PNG ou JPG de 3 Mo maximum')
 let img=await createImageBitmap(file),canvas=document.createElement('canvas'),scale=Math.min(1,220/img.width,150/img.height)
 canvas.width=Math.max(1,Math.round(img.width*scale));canvas.height=Math.max(1,Math.round(img.height*scale))
 canvas.getContext('2d').drawImage(img,0,0,canvas.width,canvas.height);img.close()
 return canvas.toDataURL('image/png')
}
function signatures33(a){
 if(!a)return '<p>En attente de signature du parent.</p>'
 return '<p>Signature du parent · '+esc(a.parent)+' · '+date33(a.date_parent)+'</p>'+(a.direction?'<p>Signature de la direction · '+esc(a.direction)+' · '+date33(a.date_direction)+'</p>':'<p>En attente de la direction.</p>')
}
function actions33(x){
 const e=x.etat,c=x.cycle,id=x.id,dir=reg.admin,parent=!reg.agent,a=c.accord
 let out=dir?'<details><summary>Interventions sur le dossier</summary>'+historique33(x.traces)+'</details>':''
 if(c.sortie)return out
 const motif='<label>Motif obligatoire<textarea name=motif required maxlength=500></textarea></label>'
 if(['admis','inscrit'].includes(e)){
  if(c.dispense)out+=line('Dérogation accordée',esc(c.dispense))
  if(dir&&e==='admis'&&c.minimum>0&&!a)out+='<details><summary>Accorder une dérogation de paiement</summary>'+form31('derogation','<label>Nouveau minimum en MAD<input required type=number min=0 step=0.01 max="'+(c.minimum-0.01).toFixed(2)+'" name=minimum></label>Le total dû reste inchangé.'+motif+submit('Accorder la dérogation'),id)+'</details>'
  out+='<details><summary>Contrat · '+(a?.direction?'Signé des deux côtés':a?'Signé par le parent':'À signer')+'</summary>'+signatures33(a)
  if((parent&&!a)||(dir&&a&&!a.direction)){
   out+=line('Frais',mad32(c.frais))+line('Minimum',mad32(c.minimum))+'<p>'+esc(c.conditions)+'</p>'+form31(a?'contresigner':'signer',input31('signataire','Prénom et nom du signataire','',true)+'<label><input type=checkbox required name=accord value=oui> J’ai lu et accepté le contrat de cet élève. Je signe avec mon compte personnel.</label>'+submit(a?'Contresigner':'Signer le contrat'),id)
  }
  if(dir&&a)out+=form31('resilier',motif+submit('Retirer les signatures et archiver le contrat'),id)
  out+='</details>'
 }
 if(e==='inscrit'&&dir)out+='<details><summary>Clôturer l’inscription</summary>'+form31('clore','<label>Type<select name=fin><option value=abandon>Abandon en cours d’année</option><option value=annulation>Annulation administrative</option></select></label>'+motif+submit('Clôturer et libérer la place'),id)+'</details>'
 if((dir||parent)&&['envoye','brouillon','verifie','complement','admis'].includes(e))out+='<details><summary>Désistement</summary>'+form31('desistement',motif+submit('Confirmer le désistement'),id)+'</details>'
 return out
}
async function special33(op,o,base){
 if(op==='charte'){
  const logo=o.image?.size?await logo33(o.image):o.effacer?'':reg.charte.logo
  return admissions(op,{prefixe:o.prefixe,largeur:o.largeur,prochain:o.prochain,couleur:o.couleur,logo})
 }
 if(['signer','contresigner'].includes(op)){
  const c=reg.rows.find(x=>x.id===base.id).cycle
  if(confirm('Signer avec votre identité et horodater cet accord ?'))return admissions(op,{...base,...o,frais:c.frais,conditions:c.conditions,minimum:c.minimum})
 }else if(confirm(['desistement','clore'].includes(op)?'Clôture définitive. Les sommes déjà enregistrées seront conservées sans remboursement automatique. Continuer ?':'Confirmer cette intervention motivée ?'))return admissions(op==='clore'?o.fin:op,{...base,...o})
}

function comparePanel33(){
 return '<details><summary>Massar · Comparer deux classeurs XLSX</summary><p>Comparaison locale des feuilles et des titres. Utilisez un modèle vierge de la campagne visée. Aucun envoi à Massar.</p>'+form31('comparer','<label>Modèle de référence<input type=file name=modele accept=".xlsx" required></label><label>Classeur à contrôler<input type=file name=candidat accept=".xlsx" required></label><label>Ligne des titres à vérifier sur chaque feuille<input type=number min=1 max=100 value=1 required name=ligne></label>'+submit('Comparer les structures'))+'<div id=rapport33 role=status></div></details>'
}
async function structure33(file,ligne){
 if(file.size>5000000)throw Error('Fichier supérieur à 5 Mo')
 const archive=await unpack(await file.arrayBuffer())
 const previous=[files,sheets,grid,activeSheet]
 try{
  readBook(archive)
  return sheets.map(([path,name])=>{
   readSheet(path)
   const titles=grid[ligne]||{}
   return {name,cols:Object.fromEntries(Object.keys(titles).sort().filter(k=>titles[k].trim()).map(k=>[k,titles[k].trim()]))}
  })
 }finally{[files,sheets,grid,activeSheet]=previous}
}
async function compare33(o){
 const zone=$('rapport33');zone.textContent='Analyse locale…'
 try{
  const a=await structure33(o.modele,o.ligne),b=await structure33(o.candidat,o.ligne),errors=[]
  if(a.length!==b.length)errors.push('Nombre de feuilles différent')
  a.forEach((r,i)=>{
   const t=b[i]
   if(!t||r.name!==t.name){errors.push('Feuille '+(i+1)+' absente, renommée ou déplacée');return}
   if(!Object.keys(r.cols).length||Object.values(r.cols).includes('#FORMULE'))errors.push(r.name+' · ligne de référence vide ou calculée')
   for(const k of new Set([...Object.keys(r.cols),...Object.keys(t.cols)])){
    if(r.cols[k]!==t.cols[k])errors.push(r.name+' · colonne '+k+' absente, supplémentaire ou modifiée')
   }
  })
  zone.innerHTML=errors.length?'<b>'+errors.length+' écart(s)</b>'+errors.slice(0,40).map(v=>'<p>'+esc(v)+'</p>').join(''):'<b>Structures identiques</b> · '+a.length+' feuille(s). Vérifiez ensuite les données. Ce résultat ne certifie pas une importation dans Massar.'
 }catch(e){zone.textContent='Comparaison impossible. Vérifiez les fichiers XLSX.';throw e}
}
