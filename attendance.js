const rolesUI={parent:'Parent',eleve:'Élève',enseignant:'Enseignant',surveillance:'Vie scolaire',direction:'Direction'}
const reasons=['Santé','Transport','Famille','Autre'],flowLabels={pending:'À contrôler',open:'À justifier',submitted:'En attente de traitement',more:'Complément demandé',rejected:'Refusé',accepted:'Justifié',void:'Annulé'}
const roster=()=>[kid[0],...(k?['Amal Karim','Ali Amine']:['Yasmine Filali','Mehdi Saïd'])]
const hours=[8,10,11,14,15],abbr=v=>v.split('-').reverse().join('/'),stamp=()=>new Date().toLocaleString('fr-FR'),available=x=>x.visible&&x.person===0,openProof=x=>['open','more','rejected','submitted'].includes(x.state),statusChip=x=>pill(flowLabels[x.state],!['accepted','void'].includes(x.state)),summary=x=>(x.minutes?'Retard · '+x.minutes+' min':'Absence')+' · '+abbr(x.day)+' · '+x.hour+' h',keyCall=(day,hour)=>day+'-'+hour
let pickedDay='2027-01-04',pickedHour=10,filterState='inbox',rangeStart='',rangeEnd=''
function makeEvent(id,person,day,hour,minutes,state,visible){
return {id,person,day,hour,minutes,state,visible,v:1,proofs:[],history:[{text:flowLabels[state],by:'Vie scolaire',date:abbr(day)}]}
}
function initSchool(){
if(d.school)return
d.school={calls:{},events:[makeEvent('A01',0,'2027-01-04',8,0,'open',true),makeEvent('R02',0,'2026-12-15',8,12,'accepted',true)]}
d.school.calls[keyCall('2027-01-04',8)]={day:'2027-01-04',hour:8,items:[1,0,0],minutes:[0,0,0],sent:true,v:1}
}
const eventsOf=()=>d.school.events,own=()=>eventsOf().filter(available),findEvent=id=>eventsOf().find(x=>x.id==id),pendingItems=()=>eventsOf().filter(x=>['pending','submitted'].includes(x.state)||x.correction),teacherIndex=(day,hour)=>(hours.indexOf(+hour)+k+(new Date(day+'T12:00:00Z').getUTCDay()+6)%7)%3
function roleBar(){
return '<div class="row roles"><small>Démo · Changer de rôle</small><select aria-label="Changer de rôle" onchange="switchTo(this.value)">'+Object.entries(rolesUI).map(([n,t])=>'<option value="'+n+'" '+(n==role?'selected':'')+'>'+t+'</option>').join('')+'</select></div>'
}
function switchTo(r){if(r=='surveillance'){filterState='inbox';rangeStart=rangeEnd=''}location.hash='#/'+r+'/'+k+'/'+({parent:'absences',eleve:'absences',enseignant:'appel',surveillance:'controle',direction:'bilan'}[r])}
const staffRoute=(r,t,p='')=>'<a class="'+(role==r?'on':'')+'" href="#/'+r+'/'+k+'/'+t+'">'+p+'</a>'
function trail(x,text,by=rolesUI[role]){x.v++;x.history.unshift({text,by,date:stamp()})}
function logView(x){return '<details><summary>Historique · '+x.history.length+'</summary>'+x.history.map(a=>'<div class=line>'+e(a.text)+'<small>'+e(a.by)+' · '+e(a.date)+'</small></div>').join('')+'</details>'}
function ping(x,msg){if(available(x))d.alerts.unshift({msg:summary(x)+' · '+msg,target:x.minutes?'late':'absence',audience:'all',ref:x.id})}
function checkVersion(x,v){if(!x||v!=null&&Number(v)!=x.v)throw Error('Le dossier a changé. Actualisez la page avant de continuer.')}
function commit(msg,to){
save(msg)
if(to)location.hash=to
}
function familyBanner(){let x=own().find(a=>a.day=='2027-01-04'&&a.hour==10&&a.state!='void');return x?pill(x.minutes?'Retard · '+x.minutes+' min':'Absence à 10 h',true):pill(d.school.calls[keyCall('2027-01-04',10)]?.items[0]===0?'Présence à 10 h':'Séance de 10 h')}
function priorityRow(){let x=own().find(x=>openProof(x));return x?row('absence',summary(x),flowLabels[x.state],x.id,'clock'):row('absence','Assiduité','Consulter l’historique','','clock')}
function metrics(items){
let a=items.filter(x=>x.visible&&x.state!='void'),b=a.filter(x=>!x.minutes)
return line('Absences',b.length+' h')+line('Retards',a.filter(x=>x.minutes).length+' · '+a.reduce((s,x)=>s+x.minutes,0)+' min')+line('Justifiés',a.filter(x=>x.state=='accepted').length)+line('Justificatifs à examiner',a.filter(x=>x.state=='submitted').length)+line('Réponse attendue',a.filter(x=>['open','more','rejected'].includes(x.state)).length)
}
function absence(){
let items=own(),late=key=='late'||sub=='retards',ls=items.filter(x=>!!x.minutes==late)
if(sub=='statistiques')return card('Depuis le début de l’année',metrics(items)+printButton())
if(sub=='historique')return card('Historique',items.map(x=>line(summary(x),statusChip(x))+logView(x)).join('')+printButton())
let x=items.find(z=>z.id==sub)
if(!x)return card(late?'Mes retards':'Mes absences',ls.map(z=>row('absence',summary(z),flowLabels[z.state],z.id,'clock')).join('')||empty('Aucun signalement.'))+'<div class=flex>'+link('absence','Absences')+link('absence','Retards','retards')+link('absence','Historique','historique')+link('absence','Statistiques','statistiques')+'</div>'
let a=x.proofs.at(-1),i=teacherIndex(x.day,x.hour)
if(detail=='justifier'&&P&&openProof(x))return card('Justifier · '+summary(x),form('justify','<input type=hidden name=v value="'+x.v+'">'+field('Motif',select('reason',reasons,a?.reason))+field('Explication','<textarea required name=text maxlength=500>'+e(a?.text)+'</textarea>')+attach()+(a?.file?'<label><input name=remove type=checkbox> Retirer le fichier précédent</label>':'')+'<small>Utilisez uniquement des données fictives. Les versions précédentes restent conservées.</small>','Transmettre à la vie scolaire'))
return card(summary(x),line('Cours',subjects[i])+line('Enseignant',teachers[i])+line('Classe',kid[1])+statusChip(x)+(P&&x.reply?'<p>Réponse de l’école · '+e(x.reply)+'</p>':'')+(P&&a?showProofs(x):'')+'<div class="flex tabs">'+(P&&openProof(x)?link('absence',x.state=='submitted'?'Modifier':a?'Compléter':'Justifier',x.id+'/justifier','primary'):'')+(P?link('chat','Écrire à la vie scolaire','1'):'')+'</div>'+logView(x))
}
function showProofs(x){return x.proofs.slice().reverse().map((a,i)=>'<details '+(!i?'open':'')+'><summary>Version '+(x.proofs.length-i)+' · '+e(a.date)+'</summary><p>'+reasons[a.reason]+' · '+e(a.text)+'</p>'+fileLink(a.file)+'</details>').join('')}
function justify(o,file,txt){
let x=findEvent(sub);checkVersion(x,o.v)
if(role!='parent'||!available(x)||!openProof(x)||!txt||!reasons[o.reason])throw Error('Justification impossible.')
x.proofs.push({reason:+o.reason,text:txt,file:file||(o.remove?null:x.proofs.at(-1)?.file),date:stamp()})
x.state='submitted';x.reply='';trail(x,'Justificatif transmis · version '+x.proofs.length);ping(x,'Justification déposée')
commit('Transmis en démo',path('absence',x.id))
}
function staffUI(){
let n=pendingItems().length
$('head').innerHTML='<div class=row><span class=logo>'+ic('school')+kid[2]+'</span>'+pill('Démo locale')+'</div>'+roleBar()+'<div class="profile flex"><select aria-label="Classe fictive" onchange="staffKid(+this.value)">'+kids.map((x,i)=>'<option value="'+i+'" '+(i==k?'selected':'')+'>'+x[2]+' · '+x[1]+'</option>').join('')+'</select></div>'
$('tabs').innerHTML=staffRoute('enseignant','appel',ic('check')+'Appel')+staffRoute('surveillance','controle',ic('bell')+'Contrôle '+n)+staffRoute('parent','absences',ic('home')+'Parent')+staffRoute('eleve','absences',ic('book')+'Élève')+staffRoute('direction','bilan',ic('chart')+'Bilan')
document.title=rolesUI[role]+' · '+kid[2]
$('screen').innerHTML='<h1>'+({enseignant:'Feuille d’appel',surveillance:'Vie scolaire',direction:'Bilan d’assiduité'}[role])+'</h1>'+(role=='enseignant'?rollPage():role=='surveillance'?controlPage():directionPage())+'<p class=note>Simulation locale · '+kid[1]+' · 2026 / 2027<br>Seul le premier élève de la classe dispose de portails famille dans cette démo.</p>'
}
function staffKid(i){filterState='inbox';rangeStart=rangeEnd='';location.hash='#/'+role+'/'+i+'/'+slug}
function sessionFields(){
return '<div class=grid>'+field('Date','<input type=date min=2026-09-01 max=2027-07-31 value="'+pickedDay+'" onchange="chooseDay(this)">')+field('Séance','<select onchange="pickedHour=+this.value;render()">'+hours.map(h=>'<option value="'+h+'" '+(h==pickedHour?'selected':'')+'>'+h+' h · '+subjects[teacherIndex(pickedDay,h)]+'</option>').join('')+'</select>')+'</div>'
}
function chooseDay(el){if(!el.value||!el.validity.valid||[0,6].includes(new Date(el.value+'T12:00:00Z').getUTCDay())){el.value=pickedDay;notify('Choisissez un jour de classe du lundi au vendredi.');return}pickedDay=el.value;render()}
function rollPage(){
let id=keyCall(pickedDay,pickedHour),a=d.school.calls[id],sent=a?.sent,t=teacherIndex(pickedDay,pickedHour),labels=['Présent','Absent','Retard','Non renseigné']
let header=card('',sessionFields()+line(kid[1]+' · '+rooms[t],teachers[t])+pill(sent?'Transmis':a?'Brouillon':'Nouvel appel',!sent))
let rows=roster().map((name,i)=>{
let v=a?.items[i]??3,x=eventsOf().find(z=>z.day==pickedDay&&z.hour==pickedHour&&z.person==i)
return '<article><b>'+name+'</b>'+(i==0?'<small>Dossier famille disponible</small>':'')+(sent?line(labels[v]+(v==2?' · '+a.minutes[i]+' min':''),x?statusChip(x):pill('Présent')):'<div class=flex>'+select('s'+i,labels,v).replace('<select','<select aria-label="État '+name+'" onchange="minuteBox(this,'+i+')"')+'<label id=min'+i+' '+(v!=2?'hidden':'')+'>Minutes<input type=number name=m'+i+' min=1 max=59 value="'+(a?.minutes[i]||'')+'" '+(v==2?'':'disabled')+'></label></div>')+'</article>'}).join('')
let options=sent?form('correct',field('Élève à corriger',select('person',roster()))+area('Motif de correction')+'<input type=hidden name=v value="'+a.v+'">','Demander une correction'):form('roll','<input type=hidden name=v value="'+(a?.v||0)+'">'+btn('Tous présents','everyone(this)')+rows+field('Traitement',select('mode',['Transmettre à la vie scolaire','Enregistrer le brouillon']))+'<small>Enregistrez avant de changer de séance.</small>','Enregistrer')
return header+(sent?card('Appel transmis','<p>Les absences et les retards doivent être contrôlés avant d’être communiqués à la famille.</p>'+primary('Ouvrir le contrôle','switchTo(\'surveillance\')'))+rows+card('Appel verrouillé',options):options)+card('Séances enregistrées',Object.values(d.school.calls).map(z=>line(abbr(z.day)+' · '+z.hour+' h',btn(z.sent?'Transmis':'Brouillon',"pickedDay='"+z.day+"';pickedHour="+z.hour+";render()"))).join(''))
}
function minuteBox(el,i){$('min'+i).hidden=el.value!=2;el.form.elements['m'+i].disabled=el.value!=2}
function everyone(b){roster().forEach((_,i)=>{let z=b.form.elements['s'+i];z.value=0;minuteBox(z,i)})}
function newSignal(i,minutes){
let x=makeEvent('S'+(eventsOf().length+1),i,pickedDay,pickedHour,minutes,'pending',false)
x.history=[{text:'Appel transmis',by:'Enseignant',date:stamp()}];eventsOf().unshift(x);return x
}
function recordCall(o){
let id=keyCall(pickedDay,pickedHour),old=d.school.calls[id],sent=o.mode=='0',items=roster().map((_,i)=>+o['s'+i]),minutes=items.map((n,i)=>n==2?+o['m'+i]:0)
if(role!='enseignant'||old?.sent||+o.v!=(old?.v||0))throw Error('Appel déjà envoyé ou modifié.')
if(items.some(v=>![0,1,2,3].includes(v))||sent&&items.includes(3))throw Error('Complétez chaque ligne avant l’envoi.')
if(items.some((v,i)=>v==2&&(!Number.isInteger(minutes[i])||minutes[i]<1||minutes[i]>59)))throw Error('Précisez un retard de 1 à 59 minutes.')
d.school.calls[id]={day:pickedDay,hour:pickedHour,items,minutes,sent,v:+o.v+1}
if(sent)items.forEach((n,i)=>{if(n)newSignal(i,minutes[i])})
filterState='inbox';commit(sent?'Appel transmis · Ouvrez Contrôle':'Brouillon enregistré')
}
function correction(o){
let call=d.school.calls[keyCall(pickedDay,pickedHour)];checkVersion(call,o.v)
if(role!='enseignant'||!call.sent||!o.text.trim()||!roster()[o.person])throw Error('Vérifiez la demande.')
let x=eventsOf().find(z=>z.day==pickedDay&&z.hour==pickedHour&&z.person==o.person)
if(x?.correction||x?.state=='void')throw Error('Déjà en traitement ou annulé.')
if(!x){x=newSignal(+o.person,0);x.fromPresent=true}
x.correction=o.text.trim();call.v++;trail(x,'Correction demandée');filterState='inbox';commit('Demande transmise')
}
function controlPage(){
let x=findEvent(sub)
if(x){
let review=x.state=='submitted',pending=x.state=='pending',opts=x.correction?(x.fromPresent?['Constater une absence','Maintenir la présence']:['Annuler le signalement','Maintenir le signalement']):pending?['Confirmer et informer la famille','Annuler le signalement']:review?['Accepter le justificatif','Demander un complément','Refuser le justificatif','Annuler le signalement']:['Annuler le signalement']
return link('controle','‹ File de contrôle','','back')+card(roster()[x.person],line(summary(x),statusChip(x))+(x.correction?'<p>Correction demandée · '+e(x.correction)+'</p>':'')+showProofs(x)+(x.reply?'<p>'+e(x.reply)+'</p>':'')+logView(x))+(x.state=='void'?'':card('Décision',form('decision','<input type=hidden name=v value="'+x.v+'">'+field('Action',select('action',opts))+field('Réponse au parent · obligatoire pour un refus, une annulation ou un complément','<textarea name=reply maxlength=500></textarea>'),'Valider la décision')))
}
let list=filtered().filter(z=>filterState=='all'||(filterState=='inbox'?pendingItems().includes(z):z.state==filterState))
return card('À traiter · '+pendingItems().length,'<small>Classe '+kid[1]+' · Signalements et pièces en attente</small>','hero')+card('Filtrer',rangeUI()+field('Statut','<select onchange="filterState=this.value;render()">'+Object.entries({inbox:'À traiter',all:'Tous',...flowLabels}).map(([i,t])=>'<option value="'+i+'" '+(filterState==i?'selected':'')+'>'+t+'</option>').join('')+'</select>'))+card('Dossiers · '+list.length,list.map(y=>row('controle',roster()[y.person]+' · '+(y.correction?'Correction':flowLabels[y.state]),summary(y)+(y.person==0?' · Portail famille':''),y.id,'check')).join('')||empty('Aucun dossier pour ce filtre.'))
}
function decide(o){
let x=findEvent(sub);checkVersion(x,o.v);let a=+o.action,n=o.reply.trim(),s=x.state,change
if(role!='surveillance'||s=='void')throw Error('Opération indisponible.')
if(x.correction)change=x.fromPresent?(a?'void':'open'):(a?s:'void')
else if(s=='pending')change=a?'void':'open'
else if(s=='submitted')change=['accepted','more','rejected','void'][a]
else change='void'
if(!change||(['more','rejected','void'].includes(change)||x.correction&&a)&&!n)throw Error('Indiquez le motif de la décision.')
if(change=='void'&&!confirm('Annuler ce signalement et le retirer des cumuls ?'))return
let was=x.visible;x.visible=was||change!='void';x.state=change;x.reply=n;x.correction='';x.fromPresent=false
let call=d.school.calls[keyCall(x.day,x.hour)]
if(call){call.items[x.person]=change=='void'?0:x.minutes?2:1;call.v++}
trail(x,s==change?'Signalement maintenu':flowLabels[change]);ping(x,flowLabels[change]);filterState='inbox'
commit('Décision enregistrée',path('controle'))
}
function rangeUI(){return '<div class=grid>'+field('Du','<input type=date value="'+rangeStart+'" onchange="rangeStart=this.value;render()">')+field('Au','<input type=date value="'+rangeEnd+'" onchange="rangeEnd=this.value;render()">')+'</div>'+btn('Toute l’année',"rangeStart=rangeEnd='';render()")+(rangeStart&&rangeEnd&&rangeStart>rangeEnd?'<p>Dates inversées.</p>':'')}
function filtered(){return eventsOf().filter(x=>(!rangeStart||x.day>=rangeStart)&&(!rangeEnd||x.day<=rangeEnd))}
function directionPage(){
let all=filtered(),a=all.filter(x=>x.visible&&x.state!='void')
return card(kid[2]+' · '+kid[1],rangeUI())+card('Assiduité confirmée',metrics(a)+line('Contrôles en attente',all.filter(x=>x.state=='pending').length))+
card('Par élève',roster().map((name,i)=>'<details><summary>'+name+' · '+a.filter(x=>x.person==i).length+' événement(s)</summary>'+metrics(a.filter(x=>x.person==i))+'</details>').join('')+printButton()+btn('Exporter CSV','exportStats()'))+empty('Les signalements annulés ou non confirmés ne figurent pas dans les cumuls. Les pièces restent réservées à la vie scolaire et au parent.')
}
function exportStats(){download('Assiduite-'+kid[3]+'.csv','\ufeffÉlève;Date;Heure;Absence (h);Retard (min);Statut\r\n'+filtered().filter(x=>x.visible&&x.state!='void').map(x=>[roster()[x.person],x.day,x.hour,x.minutes?0:1,x.minutes,flowLabels[x.state]].join(';')).join('\r\n'),'text/csv;charset=utf-8')}
