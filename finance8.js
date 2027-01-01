function home8(){
 return ['direction','secretariat','parent'].includes(data.role)?section('Facturation','<p>Factures, soldes et encaissements selon vos droits.</p>'+btn('Ouvrir','run(()=>page8())','primary')):''
}
function page8(op='lire',o={}){
 const s=session
 return run(async()=>{
  const r=await send('/rest/v1/rpc/edu_finance',{op,payload:o})
  if(s!==session)return
  if(r.deja){notify('Encaissement déjà enregistré');return}
  view='finance';draw8(r)
 })
}
const mad8=c=>(Number(c||0)/100).toLocaleString('fr-FR',{maximumFractionDigits:2})+' MAD'
function draw8(r){
 $('tabs').innerHTML=nav8()
 const staff=['direction','secretariat'].includes(data.role)
 let h='<h1>Facturation · '+esc(r.site||'')+'</h1>'+
  section('Factures émises · '+(r.factures||[]).length,(r.factures||[]).map(f=>
   '<article>'+line(f.reference+' · '+f.objet,mad8(f.net_cents))+
   line('Remise',mad8(f.remise_cents))+line('Reste à payer',mad8(f.solde_cents))+
   (staff?formOrg51(hidden421('ref',f.id)+'<label>Référence encaissement<input required name=reference></label>'+
    '<label>Montant en centimes<input required type=number min=1 max="'+f.solde_cents+'" name=montant_cents></label>'+
    '<label>Mode<select name=mode><option>virement</option><option>carte</option><option>espeches</option><option>cheque</option></select></label>'+
    motif51,action31('Encaisser','encaisser')):'')+'</article>').join('')||'<p>Aucune facture.</p>')
 if(staff)h+=section('Simulation',formOrg51(
  '<label>Base en centimes<input required type=number min=0 name=base_cents></label>'+
  '<label>Remise en centimes<input type=number min=0 name=remise_cents value=0></label>'+
  '<label>Acompte en centimes<input type=number min=0 name=acompte_cents value=0></label>'+motif51,action31('Simuler','simuler'))+
  section('Émettre une facture',formOrg51(
  '<label>Année<input required pattern="[0-9]{4}/[0-9]{4}" name=annee value="2026/2027"></label>'+
  '<label>Identité élève<input required type=number name=identite></label>'+
  '<label>Objet<input required name=objet></label><label>Référence<input required name=reference></label>'+
  '<label>Base en centimes<input required type=number min=0 name=base_cents></label>'+
  '<label>Remise en centimes<input type=number min=0 name=remise_cents value=0></label>'+motif51,action31('Émettre','emettre'))))
 $('screen').innerHTML=h
}
function nav8(){
 let pages=[['accueil','Accueil'],['dossiers','Registre']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'],['bilan','Par élève'])
 else if(data.role==='secretariat')pages.push(['finance','Finance'],['familles','Familles et sorties'])
 else pages.push(['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
