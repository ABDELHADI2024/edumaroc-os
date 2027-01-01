const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict')
const elements={},document={getElementById:id=>elements[id]??={},addEventListener(){},body:{removeAttribute(){},style:{setProperty(){}}}}
const ctx=vm.createContext({TextEncoder,TextDecoder,document,window:{scrollTo(){}},assert})
const source=fs.readFileSync('EduMaroc-Connecte.html','utf8').split('<script>')[1].split('</script>')[0]
vm.runInContext(source,ctx)
assert.match(elements.screen.innerHTML,/Se connecter/)
vm.runInContext(`for(const role of Object.keys(names)){
 data={role,site:'agdal',nom:'Atlas',eleves:[{nom:'Test',classe:'2AC',numero:1}],lignes:[{id:1,numero:1,etat:'depose',version:3,jour:'2027-01-04',heure:10,minutes:60}]}
 for(const v of ['accueil','dossiers',role==='enseignant'?'appel':role==='direction'?'bilan':'actions']){
 go(v)
 for (let id of ['screen','tabs','head']) {
 let html=$(id).innerHTML
 assert(!html.includes('undefined'))
 for(let event of html.matchAll(/on(?:click|change)="([^"]*)"/g))new Function(event[1])
 }
 if(role==='eleve'||role==='direction')assert(!$('screen').innerHTML.includes('<form'))
 }
}`,ctx)
console.log('HTML connecté : connexion et 5 profils simulés OK')
