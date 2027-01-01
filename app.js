const $=id=>document.getElementById(id),e=v=>String(v??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;'),fmt=n=>Number(n).toLocaleString('fr-FR',{maximumFractionDigits:2}),money=v=>fmt(v)+' MAD'
const paths={school:'M2 9 12 4 22 9 12 14Z M6 11v6q6 5 12 0v-6 M22 9v7',home:'M3 11 12 3 21 11V21H15V14H9V21H3Z',book:'M12 6Q7 3 2 5V19Q7 17 12 20Q17 17 22 19V5Q17 3 12 6V20',cash:'M3 5H21V19H3Z M3 10H21 M7 15H11',chat:'M3 4H21V17H9L4 21V17H3Z M7 9H17 M7 13H13',more:'M4 4H10V10H4Z M14 4H20V10H14Z M4 14H10V20H4Z M14 14H20V20H14Z',day:'M3 6H21V21H3Z M7 3V8 M17 3V8 M3 11H21 M8 15H11',check:'M5 4H19V21H5Z M9 12L12 15L17 9',chart:'M4 20V13 M11 20V8 M18 20V4 M2 20H22',bell:'M5 10A7 7 0 0 1 19 10V15L21 18H3L5 15Z M10 21H14',arr:'M9 6L15 12L9 18',clock:'M22 12A10 10 0 1 1 2 12A10 10 0 1 1 22 12 M12 6V12L16 14',bus:'M5 3H19V19H5Z M5 12H19 M8 16H9 M15 16H16 M7 19V22 M17 19V22'}
const ic=n=>'<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round"><path d="'+paths[n]+'"/></svg>'
const kids=[['Lina Amrani','2AC A','Groupe Atlas','AT-2045','#08796d','#102443'],['Adam Amrani','6e B','École Al Manar','AM-0612','#6551a6','#202146']]
const subjects=['Mathématiques','Français','Sciences'],teachers=['Mme Alaoui','M. Benali','Mme Idrissi'],rooms=['B12','A05','Labo 2'],topics=['Fractions','Le récit','Le cycle de l’eau'],texts=['Pour additionner deux fractions, commence par les écrire avec un même dénominateur. Exemple : 1/2 + 1/4 = 3/4.','Un récit commence par une situation initiale. Un événement vient ensuite modifier cet équilibre.','La chaleur provoque l’évaporation. La vapeur refroidit et se condense. Les précipitations ramènent l’eau au sol.'],work=['Résoudre les exercices 3 et 4 page 25. Détailler le calcul.','Rédiger le début d’un récit en huit lignes.','Dessiner et légender le cycle de l’eau.'],days=['Lundi','Mardi','Mercredi','Jeudi','Vendredi'],events=[['Contrôle de mathématiques','20270108','09:00 · B12 · 60 min · Règle et stylos'],['Évaluation de français','20270112','10:00 · A05 · 45 min · Lecture et rédaction'],['Réunion des familles','20270114','17:00 · Amphithéâtre'],['Visite du musée','20270121','09:00 · Départ à l’école · 60 MAD']]
const menu={parent:[['Accueil','home'],['Scolarité','book'],['Finance','cash'],['Messages','chat'],['Plus','more']],eleve:[['Accueil','home'],['Planning','day'],['Travail','book'],['Résultats','chart'],['Plus','more']]}
const fresh=()=>({status:{},files:{},requests:[],messages:[],payments:[],star:{},todo:[],alerts:[],read:{},prefs:{},contact:{},answers:{}})
let db;try{db=JSON.parse(localStorage.getItem('eduFamilyV2'))}catch{}
db??=[fresh(),fresh()]
let role,k,d,kid,P,mods,slug,M,key,sub,detail,noticeTimer,session={}
const user=()=>P?'Parent':'Élève',mod=t=>mods.find(x=>x.key==t),path=(t='',rest='')=>'#/'+role+'/'+k+'/'+(mod(t)?.slug||t||'accueil')+(rest?'/'+rest:''),link=(t,label,rest='',cl='')=>'<a class="'+cl+'" href="'+path(t,rest)+'">'+label+'</a>',btn=(s,act,cl='')=>'<button type=button class="'+cl+'" onclick="'+e(act)+'">'+s+'</button>',primary=(s,a)=>btn(s,a,'primary'),pill=(s,w=false)=>'<i class="'+(w?'wait':'')+'">'+e(s)+'</i>',card=(t,body,cl='')=>'<section class="'+cl+'">'+(t?'<h2>'+t+'</h2>':'')+body+'</section>',line=(t,v)=>'<div class="row line"><span>'+t+'</span><b>'+v+'</b></div>',row=(t,title,info='',rest='',ico='book')=>link(t,ic(ico)+'<span>'+title+'<small>'+info+'</small></span>'+ic('arr'),rest,'item'),select=(n,a,i=0)=>'<select name="'+n+'">'+a.map((t,j)=>'<option value="'+j+'" '+(i==j?'selected':'')+'>'+e(t)+'</option>').join('')+'</select>',field=(t,b)=>'<label>'+t+b+'</label>',textField=(t,n='text',v='')=>field(t,'<input required maxlength=140 name="'+n+'" value="'+e(v)+'">'),area=t=>field(t,'<textarea required maxlength=1500 name=text></textarea>'),form=(type,content,b='Enregistrer')=>'<form data-kind="'+type+'">'+content+'<button class=primary>'+b+'</button></form>',printButton=()=>btn('Imprimer / PDF','window.print()'),subjectsList=fn=>subjects.map((s,j)=>fn(s,j)).join(''),empty=t=>'<p class=muted>'+t+'</p>',dateLabel=v=>v.slice(6)+'/'+v.slice(4,6)+'/'+v.slice(0,4),paid=j=>d.payments.filter(x=>x.j==j).reduce((v,x)=>v+x.amount,0),bill=j=>[k?550:700,150][j],balance=j=>Math.round((bill(j)-paid(j))*100)/100,total=()=>balance(0)+balance(1),billNames=['Scolarité','Transport'],billDate=['10/01/2027','15/01/2027'],num=j=>kid[3]+'-F0'+(j+1),marks=()=>k?[[12,15],[16,14],[14,16]]:[[14,16],[15,17],[13,18]],avg=a=>a.reduce((n,v)=>n+v,0)/a.length,general=()=>fmt(avg(marks().flat())),muted=()=>d.prefs[role]?.quiet
function notify(s){$('toast').textContent=s;clearTimeout(noticeTimer);noticeTimer=setTimeout(()=>$('toast').textContent='',3200)}
function save(msg,target='',audience=role){
if(target)d.alerts.unshift({msg,target,audience})
let ok=true;try{localStorage.setItem('eduFamilyV2',JSON.stringify(db))}catch{ok=false}
render();notify(ok?msg:'Stockage indisponible ou plein. Modification en mémoire seulement.')
}
function changeRole(){let other=P?'eleve':'parent';location.hash='#/'+other+'/'+k+'/'+(key=='absence'?'absences'+(findEvent(sub)?'/'+sub:''):'accueil')}
function changeKid(n){filterState='inbox';rangeStart=rangeEnd='';location.hash='#/'+role+'/'+n+'/accueil'}
function alerts(){return [...d.alerts,{msg:'Français · Contrôle publié',target:'marks',audience:'all'},{msg:'Signalement du 04/01 · 8 h',target:'absence',ref:'A01',audience:'all'},{msg:'Facture de janvier disponible',target:'invoices',audience:'parent'}].map((a,j,l)=>({...a,id:l.length-j})).filter(a=>[role,'all'].includes(a.audience)&&mod(a.target))}
function render(){
let a=location.hash.slice(1).split('/');role=Object.hasOwn(rolesUI,a[1])?a[1]:'parent';P=role=='parent';mods=catalog[role]||[];k=a[2]=='1'?1:0;kid=kids[k];d=db[k];initSchool();slug=a[3]||'accueil';try{slug=decodeURIComponent(slug)}catch{slug='inconnu'};M=mods.find(x=>x.slug==slug);key=M?.key;sub=a[4]||'';detail=a[5]||''
if(!catalog[role]){document.body.className='';document.body.style.setProperty('--a',kid[4]);document.body.style.setProperty('--n',kid[5]);return staffUI()}
let pref=d.prefs[role]||{},unread=alerts().filter(a=>!d.read[role+a.id]).length
document.body.className=pref.big?'big':'';document.body.style.setProperty('--a',kid[4]);document.body.style.setProperty('--n',kid[5])
$('head').innerHTML='<div class=row><span class=logo>'+ic('school')+kid[2]+'</span><div class=flex>'+link('alerts',ic('bell')+(!muted()&&unread?' '+unread:'')+'<span style="position:absolute;clip-path:inset(100%)">Notifications</span>')+btn(P?'Voir élève':'Voir parent','changeRole()')+'</div></div><div class="profile flex"><span class=avatar>'+kid[0].split(' ').map(z=>z[0]).join('')+'</span>'+(P?'<select aria-label="Choisir un enfant" onchange="changeKid(this.value)">'+kids.map((z,i)=>'<option value="'+i+'" '+(i==k?'selected':'')+'>'+z[0]+' · '+z[1]+'</option>').join('')+'</select>':'<b>'+kid[0]+' · '+kid[1]+'</b>')+'<small>'+user()+'</small></div>'
let group=menu[role].find(([t])=>(t=='Messages'?'echanges':t.toLowerCase())==slug)?.[0],tab=group||(menu[role].some(([t])=>t==M?.group)?M.group:'Plus')
$('head').innerHTML+=roleBar();$('tabs').innerHTML=menu[role].map(([t,i])=>link(t=='Messages'?'echanges':t.toLowerCase(),ic(i)+t,'',tab==t?'on':'')).join('')
let back=sub?link(key,'‹ '+M?.name,'','back'):M?link(tab=='Messages'?'echanges':tab.toLowerCase(),'‹ '+tab,'','back'):''
let title=M?.name||group||'Page introuvable'
document.title=title+' · '+kid[2]
$('screen').innerHTML=back+(slug=='accueil'?home():('<h1>'+title+'</h1>'+(M?view():group?directory(group):link('accueil','Retour à l’accueil'))))+'<div class=note>Démo locale · Semaine du 4 janvier 2027<br>Données fictives · Aucun envoi externe</div>'
}
function directory(g){
let all=g=='Plus',a=mods.filter(x=>all||x.group==g)
return (all?'<input type=search aria-label="Chercher" placeholder="Rechercher parmi les 40 fonctions" oninput="search(this.value)">':'')+[...new Set(a.map(x=>x.group))].map(n=>card(all?n:'',a.filter(x=>x.group==n).map(x=>row(x.key,x.name,x.action,'',({Finance:'cash',Messages:'chat',Planning:'day',Résultats:'chart',Compte:'more'})[n]||'book')).join(''))).join('')+'<p id=none hidden>Aucun résultat. Essayez un autre mot.</p>'
}
function search(s){let clean=t=>t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'');let nr=0;document.querySelectorAll('main section').forEach(c=>{let count=0;c.querySelectorAll('.item').forEach(a=>{let y=clean(a.textContent).includes(clean(s));a.style.display=y?'flex':'none';if(y)count++});nr+=count;c.hidden=!count});$('none').hidden=!!nr}
function tile(t,i,v,h){return link(t,ic(i)+'<b>'+v+'</b><small>'+h+'</small>','','tile')}
function guideFlow(){return '<details class=guide><summary>Tester le circuit des absences</summary><p>1. Enseignant · Choisissez Tous présents, puis passez '+kid[0]+' en Absent et enregistrez.</p><p>2. Vie scolaire · Ouvrez le signalement de 10 h et confirmez-le.</p><p>3. Parent · Justifiez la séance de 10 h. Utilisez un texte fictif.</p><p>4. Vie scolaire · Acceptez le dépôt ou demandez un complément.</p><p>5. Consultez l’état dans Élève puis le bilan dans Direction.</p>'+primary('Commencer l’appel',"switchTo('enseignant')")+'</details>'}
function home(){
let remain=subjects.filter((_,j)=>!d.status[j]).length
return '<div class="row" style="margin-top:14px"><small>Lundi 4 janvier 2027 · 10 h 15</small>'+familyBanner()+'</div><h1>Bonjour, '+(P?'M. Amrani':kid[0].split(' ')[0])+'</h1>'+guideFlow()+card('','<small class=promo>En cours · 10 h – 11 h</small><h2>'+subjects[1+k]+' · '+rooms[1+k]+'</h2><p>'+teachers[1+k]+'<br>À 11 h · '+subjects[(2+k)%3]+'</p>'+link('schedule','Voir la journée →'),'hero')+'<div class=tiles>'+tile('homework','check',remain+' à faire','Devoirs')+tile('marks','chart',marks()[1][1]+'/20','Dernière note · Français')+(P?tile('invoices','cash',money(total()),'Reste à payer')+tile('bus','bus',k?'16 h 15':'16 h 30','Départ du bus'):tile('average','chart',general()+'/20','Moyenne générale')+tile('exam','day','8 janvier','Prochain examen'))+'</div>'+card('À suivre',P?priorityRow()+row('consent','Sortie au musée',d.consent||'Votre réponse est attendue','','day'):row('submit','Déposer un travail','Réponse, photo ou PDF','','check')+row('revision','Préparer le contrôle','Mathématiques · vendredi','','book'))+card('Accès rapides','<div class=flex>'+(P?['pay','chat','appointment','requests']:['lessons','quiz','chat','goals']).map(t=>link(t,mod(t).name)).join('')+'</div>')+card('Dernières nouvelles',alerts().slice(0,2).map(a=>row(a.target,e(a.msg),'',a.ref||'','bell')).join(''))
}
function schedule(){let i=Math.max(0,days.findIndex(v=>v==sub));return '<div class=scroll>'+days.map((s,j)=>link('schedule',s,s,i==j?'primary':'')).join('')+'</div>'+card(days[i]+' '+(4+i)+' janvier',[8,10,11,14,15].map((h,j)=>{let z=(j+i+k)%3;return '<div class="line row"><div><b>'+h+' h · '+subjects[z]+'</b><small>'+teachers[z]+' · '+rooms[z]+' · 1 h</small></div>'+(i==0&&j==1?pill('En cours'):link(P?'journal':'lessons','Cours',String(z)))+'</div>'}).join(''))}
function calendar(){return events.map(([t,v,b],i)=>key=='exam'&&i>1?'':card(t,'<p>'+dateLabel(v)+' · '+b+'</p>'+btn('Ajouter au calendrier','ical('+i+')')+(i==3&&P?link('consent','Autorisation'):'')+(i==2&&P?link('meeting','Répondre'):''))).join('')}
function download(name,body,type='text/plain;charset=utf-8'){let a=document.createElement('a');a.href=URL.createObjectURL(new Blob([body],{type}));a.download=name;a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000)}
function ical(i){let [t,v,b]=events[i];download('Atlas-'+i+'.ics',['BEGIN:VCALENDAR','VERSION:2.0','PRODID:-//EduMaroc//Mobile//FR','BEGIN:VEVENT','UID:'+kid[3]+'-'+i+'@demo.example','DTSTAMP:20270104T090000Z','DTSTART;TZID=Africa/Casablanca:'+v+'T'+b.slice(0,5).replace(':','')+'00','SUMMARY:'+t,'DESCRIPTION:'+b,'END:VEVENT','END:VCALENDAR',''].join('\r\n'),'text/calendar')}
function results(){
if(key=='marks'){let z=sub===''?-1:+sub;return '<div class=flex>'+link('marks','Toutes','',z<0?'primary':'')+subjectsList((t,i)=>link('marks',t,String(i),z==i?'primary':''))+'</div>'+subjectsList((t,i)=>z>=0&&z!=i?'':card(t,marks()[i].map((v,j)=>line('Contrôle '+(j+1)+' · '+(j?['16/12','18/12','17/12'][i]:'19/11'),v+'/20')).join('')+'<small>'+teachers[i]+' · '+['Détailler chaque étape.','Bonne construction du récit.','Vocabulaire précis.'][i]+'</small>'))}
let report=key=='report'
return card(report?'Bulletin · 1er trimestre':key=='progress'?'Contrôle 1 → Contrôle 2':'Moyenne générale',report?'<p>'+kid[2]+' · '+kid[0]+' · '+kid[1]+'<br>2026 / 2027 · Démonstration sans valeur officielle</p>':'<div class=value>'+general()+'/20</div>',report?'paper':'hero')+card('Résultats publiés',subjectsList((s,j)=>{let a=marks()[j];return line(link('marks',s,String(j)),key=='progress'?a.join(' → '):fmt(avg(a))+'/20')+'<progress max=20 value="'+avg(a)+'"></progress>'})+line('Moyenne générale',general()+'/20')+'<small>Deux contrôles par matière, tous les coefficients valent 1.</small>'+(report?'<p>Travail régulier. Poursuivre les efforts de rédaction.</p>'+printButton():link('report','Voir le bulletin')))
}
const attach=()=>field('Pièce facultative · image ou PDF, 300 Ko maximum','<input type=file name=file accept="image/png,image/jpeg,application/pdf">'),fileLink=f=>f?'<a download="'+e(f.name)+'" href="'+f.data+'">'+e(f.name)+'</a>':''
function homework(){
let j=+sub||0
if(key=='submit'&&sub&&work[j])return card(subjects[j],'<p>'+work[j]+'</p>'+form('sendWork',field('Réponse ou commentaire','<textarea name=text maxlength=2000>'+e(d.files[j]?.text)+'</textarea>')+attach(),'Déposer localement'))
return subjectsList((s,i)=>{let z=d.files[i];return card(s+' · '+(5+i)+' janvier','<p>'+work[i]+'</p>'+pill(z?'Déposé':d.status[i]?'Terminé':'À faire',!d.status[i])+(z?'<p>'+e(z.text)+'</p>'+fileLink(z.file):'')+(!P?'<div class="flex tabs">'+(!z?btn(d.status[i]?'Rouvrir':'Terminé','done('+i+')'):'')+link('submit',z?'Remplacer':'Déposer',String(i),'primary')+'</div>':''))})
}
function done(j){d.status[j]=!d.status[j];save('Devoir mis à jour','homework','all')}
function finance(){
let j=sub=='1'?1:0
if(key=='aid')return card('Remise de janvier',line('Tarif initial',money(bill(0)+100))+line('Remise familiale','−100 MAD')+line('Net facturé',money(bill(0)))+link('invoices','Facture scolarité','0'))
if(key=='receipts')return d.payments.length?d.payments.map((x,i)=>card('Reçu de simulation R'+(i+1),'<p>'+kid[2]+' · '+kid[0]+'</p>'+line('Date',x.date)+line('Facture',num(x.j))+line('Mode',x.method)+line('Versement',money(x.amount))+btn('Imprimer ce reçu','printReceipt('+i+')'),'paper')).join(''):card('Aucun reçu',link('pay','Simuler un règlement'))
if(key=='pay'&&sub)return card(billNames[j],line('Solde',money(balance(j)))+(balance(j)?form('payment',field('Montant en MAD','<input required type=number name=amount min=0.01 step=0.01 max="'+balance(j)+'" value="'+balance(j)+'">')+field('Mode fictif',select('method',['Carte','Virement','Espèces']))+'<p class=muted>Aucun débit ni transfert réel.</p>','Confirmer la simulation'):link('receipts','Voir les reçus')))
if(key=='invoices'&&sub)return card('Facture '+num(j),'<p>'+kid[0]+' · '+kid[2]+' · Janvier 2027</p>'+line('Objet',billNames[j])+line('Échéance',billDate[j])+line('Montant',money(bill(j)))+line('Réglé',money(paid(j)))+line('Solde',money(balance(j)))+(balance(j)?link('pay','Simuler un règlement',String(j),'primary'):'')+printButton(),'paper')
return card('Reste à payer','<div class=value>'+money(total())+'</div>','hero')+card('Janvier 2027',billNames.map((t,i)=>row(key=='pay'?'pay':'invoices',t+' · '+money(balance(i)),billDate[i]+' · '+(balance(i)?paid(i)?'Partiel':'À payer':'Soldée'),String(i),'cash')).join('')+link('receipts','Mes reçus'))
}
function printReceipt(i){let a=[...document.querySelectorAll('.paper')];a.forEach((el,j)=>el.hidden=i!=j);window.print();a.forEach(el=>el.hidden=false)}
const services=['Secrétariat','Vie scolaire','Infirmerie','Transport','Professeur principal'],reqKinds=['Attestation de scolarité','Changement de coordonnées','Autre demande'],slots=['07/01 · 16 h','08/01 · 17 h','12/01 · 16 h 30'],requestTypes=['requests','appointment','complaint','renew','boarding','support'],serviceIndex=()=>services[+sub]?+sub:0
function requests(){
let a=d.requests.filter(x=>x.role==role&&(key=='requests'||key==x.kind)),f=''
if(key=='requests')f=field('Document ou demande',select('choice',reqKinds))
if(key=='appointment')f=field('Service',select('service',services))+field('Créneau souhaité',select('choice',slots))
if(key=='renew')f='<p>Campagne 2027 / 2028 · Une demande ne confirme pas l’inscription.</p>'+field('Souhait',select('choice',['Réinscrire','Demander un entretien','Ne pas renouveler']))
if(key=='boarding')f='<p>Unité Atlas · Retour avant dimanche à 18 h</p>'+field('Date de sortie','<input required type=date name=day min=2027-01-04>')
return card(M.action,form('request',f+area(key=='support'?'Décris la situation. En cas d’urgence, parle directement à un adulte de confiance.':'Précisions'),'Déposer la demande'))+card('Suivi de mes demandes',a.length?a.map(x=>'<article><b>'+e(x.label)+' · #'+x.id+'</b><small>'+x.date+'</small><p>'+e(x.text)+'</p>'+pill(x.canceled?'Retirée':'Déposée localement',!x.canceled)+' '+(!x.canceled?btn('Retirer','cancelReq('+x.id+')'):'')+'</article>').join(''):empty('Aucune demande déposée.'))
}
function cancelReq(id){if(confirm('Retirer cette demande ?')){d.requests.find(x=>x.id==id).canceled=true;save('Demande retirée')}}
function toggle(n,v=true,scope='all'){d.answers[n]=d.answers[n]===v?false:v;save('Choix enregistré',key,scope)}
function single(n,yes,no,scope='all'){return '<div class=flex>'+btn(yes,"toggle('"+n+"',1,'"+scope+"')",d.answers[n]===1?'primary':'')+btn(no,"toggle('"+n+"',2,'"+scope+"')",d.answers[n]===2?'primary':'')+'</div>'}
function respond(i){d.consent=i?'Autorisée':'Refusée';save('Décision enregistrée','consent','parent')}
function markRead(){for(let a of alerts())d.read[role+a.id]=true;save('Notifications lues')}
function addTodo(index){let x=d.todo[index];x.done=!x.done;save('Liste mise à jour')}
function star(i){d.star[i]=!d.star[i];save(d.star[i]?'Support enregistré':'Support retiré')}
function supportCards(){
return subjectsList((t,i)=>{if(['favorites','offline'].includes(key)&&!d.star[i]||sub&&sub!=i)return ''
if(key=='subjects')return card(t,'<p>'+teachers[i]+'</p>'+link('lessons',topics[i],String(i)))
return card(t+' · '+topics[i],'<p>'+texts[i]+'</p><div class=flex>'+btn(d.star[i]?'★ Retirer':'☆ Enregistrer','star('+i+')')+btn('Télécharger','download(topics['+i+']+".txt",texts['+i+'])'.replaceAll('"',"'"))+'</div>')})||card('Aucun support enregistré',link('lessons','Choisir un cours'))
}
function checkAnswer(v){d.answers[key]=v;save(v?'Bonne réponse !':'Regarde la correction.')}
function transfers(){
 d.transfers ||= [];
 return card('Demande de transfert scolaire','<p>Ce parcours permet au responsable légal de préparer une demande et de suivre son état. La validation par les établissements sera réalisée dans le circuit sécurisé V4.6.</p>'+form('transfer',field('Établissement de destination',select('destination',['École Al Manar','École Riad','Autre établissement']))+field('Motif',select('reason',['Déménagement','Changement de situation familiale','Choix pédagogique','Autre']))+field('Date souhaitée','<input type=date name=day min=2027-01-01 required>')+area('Précisions (obligatoire)'),'Préparer la demande') )+card('Suivi des demandes',d.transfers.length?d.transfers.map(x=>'<article><div class=row><b>'+e(x.reference)+'</b>'+pill(x.status,true)+'</div><p>'+e(x.destination)+' · '+e(x.reason)+'</p><small>Créée le '+e(x.createdAt)+' · Date souhaitée '+e(x.day)+'</small><p>'+e(x.note||'Aucune précision')+'</p><small>Démo locale : aucune demande n’est envoyée à l’école.</small></article>').join(''):empty('Aucune demande de transfert.'))
}
function view(){
if(key=='transfers')return transfers()
if(['marks','average','report','progress'].includes(key))return results()
if(['invoices','pay','receipts','due','aid'].includes(key))return finance()
if(requestTypes.includes(key))return requests()
if(['subjects','lessons','resources','offline','favorites'].includes(key))return supportCards()
let i=serviceIndex(),value=d.answers[key],j=+sub||0
switch(key){
case 'children':return kids.map((a,i)=>card(a[0],'<p>'+a[2]+' · '+a[1]+' · 2026 / 2027</p>'+btn(k==i?'Dossier actif':'Sélectionner','changeKid('+i+')',k==i?'primary':''))).join('')
case 'profile':case 'card':return card(kid[2],'<div class=value>'+kid[0]+'</div>'+line('Classe',kid[1])+line('Matricule',kid[3])+line('Validité','2026 / 2027')+'<small>Carte de démonstration · aucun contrôle d’accès</small>'+printButton(),'hero')
case 'schedule':return schedule()
case 'calendar':case 'exam':return calendar()
case 'absence':case 'late':return absence()
case 'homework':case 'submit':return homework()
case 'journal':return subjectsList((t,i)=>sub&&sub!=i?'':card(t+' · '+topics[i],'<p>'+texts[i]+'</p>'+link('homework','Voir les devoirs')))
case 'skills':return card('Bilan du trimestre',line('Calculer une fraction',pill('Acquis'))+line('Structurer un récit',pill('En progrès',true))+line('Observer une expérience',pill('Acquis'))+'<p>Avant de rédiger, note trois étapes de ton récit.</p>')
case 'behavior':return card('Encouragement · 17 décembre','<p>Bonne entraide pendant le travail en groupe. Continue à partager tes méthodes.</p>'+pill('Vie scolaire'))
case 'follow':return card('Professeur principal','<p>Participation régulière. Prévoir deux séances de lecture de quinze minutes par semaine.</p>'+link('appointment','Demander un rendez-vous'))
case 'chat':return card('Choisir un service','<div class=flex>'+services.map((t,j)=>link('chat',t,String(j),j==i?'primary':'')).join('')+'</div>')+card(services[i],'<article>Bonjour, vous pouvez laisser votre question ici.<small>Message d’exemple</small></article>'+d.messages.filter(x=>x.role==role&&x.i==i).map(x=>'<article><p>'+e(x.text)+'</p><small>'+x.date+' · Enregistré sur cet appareil</small></article>').join('')+form('message',area('Votre message'),'Envoyer en démo'))
case 'contacts':return card('Services de l’école',services.map((t,i)=>row('chat',t,['8 h – 17 h','8 h – 16 h','9 h – 16 h','7 h – 18 h','Sur rendez-vous'][i],String(i),'chat')).join(''))
case 'news':return card('4 janvier · Direction','<p>Les contrôles reprennent cette semaine. Les salles et les horaires figurent dans la rubrique Examens.</p>'+link('exam','Voir les dates'))+card('31 décembre · Bibliothèque','<p>La salle de lecture ouvre à 8 h 30 le lundi.</p>')
case 'alerts':return card('Centre de notifications',btn('Tout marquer comme lu','markRead()')+alerts().map(a=>row(a.target,e(a.msg),d.read[role+a.id]?'Lu':'Nouveau',a.ref||'','bell')).join(''))
case 'meeting':return card('14 janvier · 17 h','<p>Réunion avec les professeurs · Amphithéâtre</p>'+single(key,'Je participe','Indisponible','parent')+pill(value==1?'Participation confirmée':value==2?'Indisponible':'Réponse attendue'))
case 'docs':return card('Attestation de scolarité','<p>'+kid[2]+' · Année 2026 / 2027</p><p>Ce modèle indique que '+kid[0]+' est inscrit(e) en classe de '+kid[1]+'.</p><small>Exemple fictif sans valeur officielle · 04/01/2027</small>'+printButton(),'paper')+link('requests','Demander un document')
case 'consent':return card('Visite du musée','<p>21 janvier · Départ 9 h, retour 15 h · 60 MAD. Prévoir un déjeuner.</p>'+pill(d.consent||'Décision attendue')+'<p>La décision reste modifiable dans cette démo.</p><div class=flex>'+primary('Autoriser','respond(1)')+btn('Refuser','respond(0)')+'</div>')
case 'bus':return card('Circuit '+(k?5:3),line('Arrêt',k?'Centre':'Agdal')+line('Passage',k?'07 h 30':'07 h 40')+line('Départ école',k?'16 h 15':'16 h 30')+link('chat','Contacter le transport','3')+(P?link('track','Étapes du trajet'):''))
case 'track':return card('Trajet du matin · exemple','<p>Aucun GPS connecté. Dernier point fictif à 7 h 55.</p>'+line('1 · Dépôt','07 h 00')+line('2 · '+(k?'Centre':'Agdal'),k?'07 h 30':'07 h 40')+line('3 · École',pill('Arrivée')))
case 'meal':return card('Menu de la semaine',['Tajine de légumes','Poulet et riz','Pâtes et salade','Poisson et légumes','Couscous'].map((s,i)=>line(days[i]+'<small>'+s+'</small>',i==0?'Aujourd’hui':P?btn(d.answers['meal'+i]?'Annuler':'Réserver',"toggle('meal"+i+"')",d.answers['meal'+i]?'primary':''):pill(d.answers['meal'+i]?'Réservé':'Non réservé'))).join(''))
case 'health':return card('Passage du 10 décembre','<p>Visite de routine enregistrée. Aucun document demandé à la famille.</p>'+link('chat','Contacter l’infirmerie','2'))
case 'library':return card('Le Tour du monde en 80 jours',line('Retour prévu','12 janvier')+btn(value?'Retirer la demande':'Demander une prolongation',"toggle('library')")+(value?pill('En attente'):''))
case 'clubs':return ['Robotique · mercredi 14 h','Théâtre · jeudi 16 h'].map((s,i)=>card(s,btn(d.answers['club'+i]?'Retirer l’inscription':'Inscription locale',"toggle('club"+i+"')"))).join('')
case 'events':return card('Journée de lecture · 19 janvier',btn(value?'Annuler ma participation':'Participer',"toggle('events',true,'eleve')"))+card('Visite du musée · 21 janvier',pill(d.consent||'Accord parental attendu'))
case 'gallery':return card('Atelier arts · illustration','<svg class=art onclick="this.classList.remove(&quot;zoom&quot;)" viewBox="0 0 360 200"><rect width="360" height="200" fill="#cff2ef"/><circle cx="267" cy="53" r="32" fill="#fab850"/><path fill="#138777" d="M0 165L123 38 280 200H0Z"/><path fill="#183d5d" d="M70 200L235 92 360 168V200Z"/><path fill="white" d="M85 77L123 38 162 78 123 65Z"/></svg><small>Paysage créé pour cette démonstration.</small>'+btn('Agrandir / réduire',"document.querySelector('.art').classList.toggle('zoom')"))
case 'poll':return card('Quel horaire pour la prochaine réunion ?',single(key,'17 h','18 h','parent')+(value?pill('Réponse enregistrée'):''))
case 'family':return card('Responsable légal · '+kid[0],form('contact',textField('Nom','guardian',d.contact.guardian||'M. Amrani')+field('Téléphone','<input required type=tel name=tel maxlength=25 value="'+e(d.contact.tel)+'">')+field('E-mail','<input required type=email name=mail value="'+e(d.contact.mail)+'">')))
case 'settings':return card('Préférences · '+user(),form('prefs',['big','quiet'].map((n,j)=>'<label><input type=checkbox name='+n+' '+(d.prefs[role]?.[n]?'checked':'')+'> '+['Agrandir le texte','Masquer le compteur d’alertes'][j]+'</label>').join('')))+card('Données locales','<p>Interface française de démonstration. Aucune donnée réelle ne doit être saisie.</p>'+btn('Réinitialiser ce dossier','resetKid()'))
case 'goals':case 'revision':return card(key=='goals'?'Mes priorités':'Plan de la semaine',form('todo',textField(key=='goals'?'Nouvel objectif':'Tâche de révision')+(key=='revision'?field('Jour',select('day',days))+field('Matière',select('subject',subjects)):''),'Ajouter')+d.todo.map((x,i)=>x.key==key?line(e(x.text),btn(x.done?'Fait ✓':'À faire','addTodo('+i+')')):'').join(''))
case 'correction':return card('Exemple corrigé','<p>1/2 + 1/4 = 2/4 + 1/4 = 3/4. On additionne les numérateurs après avoir obtenu le même dénominateur.</p>'+link('exercise','Essayer un autre calcul'))
case 'exercise':return card('Quel est le double de 3/4 ?',form('answer',textField('Réponse en fraction ou nombre décimal'),'Vérifier')+(value===undefined?'':pill(value?'Exact · 3/2':'Indice · double le numérateur',!value)))
case 'quiz':return card('Comment appelle-t-on le passage de l’eau liquide à la vapeur ?','<div class=flex>'+['Condensation','Évaporation','Fusion'].map((s,i)=>btn(s,'checkAnswer('+(i==1)+')')).join('')+'</div>'+(value===undefined?'':'<p>'+(value?'1/1 · Bravo !':'0/1 · Revois le cycle de l’eau puis réessaie.')+'</p>'))
case 'orientation':case 'help':return card(key=='help'?'Indices préparés · sans IA connectée':'Explorer des métiers',subjectsList((s,i)=>'<details><summary>'+s+'</summary><p>'+ (key=='help'?texts[i]:['Architecture, ingénierie, statistique','Journalisme, traduction, enseignement','Agronomie, environnement, recherche'][i])+'</p></details>')+link('chat','Question au professeur','4'))
default:throw Error(key)
}}
function resetKid(){if(confirm('Effacer les modifications locales des deux profils pour cet enfant ?')){db[k]=fresh();render();save('Dossier réinitialisé')}}
async function fileData(f){if(!f?.size)return null;if(f.size>300000||!['image/jpeg','image/png','application/pdf'].includes(f.type))throw Error('Utilisez une image JPG, PNG ou un PDF de 300 Ko maximum.');return {name:f.name,data:await new Promise((resolve,reject)=>{let r=new FileReader();r.onload=()=>resolve(r.result);r.onerror=()=>reject(Error('Lecture impossible'));r.readAsDataURL(f)})}}
async function handle(kind,o){
let j=+sub||0,now=new Date().toLocaleString('fr-FR'),old=location.hash,txt=o.text?.trim()
if(o.text!==undefined&&!txt&&kind!='sendWork')throw Error('Merci de compléter le texte.')
if(kind=='transfer'&&P){d.transfers ||= [];if(!o.day)throw Error('Choisissez une date souhaitée.');d.transfers.unshift({reference:'TR-'+String(Date.now()).slice(-6),destination:['École Al Manar','École Riad','Autre établissement'][o.destination],reason:['Déménagement','Changement de situation familiale','Choix pédagogique','Autre'][o.reason],day:o.day,note:txt||'',createdAt:now,status:'Préparation locale'});save('Demande préparée localement','transfers','parent');return}
if(kind=='roll')return recordCall(o)
if(kind=='correct')return correction(o)
if(kind=='decision')return decide(o)
if(['justify','sendWork'].includes(kind)){
let file=await fileData(o.file);if(old!=location.hash)return
if(kind=='justify')return justify(o,file,txt)
if(kind=='sendWork'&&!P){if(!file&&!txt)throw Error('Ajoute un fichier ou une réponse.');d.files[j]={text:txt,file};d.status[j]=true;save('Travail remis · '+subjects[j],'homework','all');location.hash=path('homework');return}}
if(kind=='payment'&&P){let n=+o.amount;if(!(n>0&&n<=balance(j))||!Number.isInteger(Math.round(n*100000)/1000))throw Error('Montant incorrect.');d.payments.push({j,amount:n,date:now,method:['Carte','Virement','Espèces'][o.method]});save('Versement simulé · '+money(n),'receipts');location.hash=path('receipts');return}
if(kind=='message'){d.messages.push({i:serviceIndex(),role,text:txt,date:now});return save('Message enregistré localement')}
if(kind=='request'){let choice=key=='requests'?reqKinds[o.choice]:key=='appointment'?services[o.service]+' · '+slots[o.choice]:key=='renew'?['Réinscrire','Entretien','Départ'][o.choice]:o.day||'';d.requests.unshift({kind:key,role,label:M.name+' · '+choice,text:txt,id:d.requests.length+1,date:now});return save('Demande déposée','requests')}
if(kind=='prefs')d.prefs[role]={quiet:!!o.quiet,big:!!o.big}
if(kind=='contact'&&P)d.contact=o
if(kind=='todo')d.todo.push({key,text:(key=='revision'?days[o.day]+' · '+subjects[o.subject]+' · ':'')+txt})
if(kind=='answer')return checkAnswer(['1.5','1,5','3/2','6/4'].includes(txt.replaceAll(' ','')))
save('Modification enregistrée')
}
document.addEventListener('submit',async ev=>{ev.preventDefault();let f=ev.target,b=f.querySelector('button');if(b.disabled)return;b.disabled=true;try{await handle(f.dataset.kind,Object.fromEntries(new FormData(f)))}catch(err){notify(err.message)}finally{b.disabled=false}})
window.addEventListener('hashchange',()=>{render();window.scrollTo(0,0)})
// ATTENDANCE
if(!location.hash)location.hash='#/parent/0/accueil'
render()
