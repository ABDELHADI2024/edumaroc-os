"""Test de rendu HTML en mémoire avec JavaScriptCore GTK 4.1. Aucun accès réseau."""
from ctypes import CDLL,c_void_p,c_char_p,c_size_t,c_int,byref
from pathlib import Path
j=CDLL('libjavascriptcoregtk-4.1.so.0')
def fn(name,args,output=c_void_p):
 f=getattr(j,name)
 f.argtypes=args
 f.restype=output
 return f
P=c_void_p
ctx=fn('JSGlobalContextCreate',[P])(None)
string=fn('JSStringCreateWithUTF8CString',[c_char_p])
run=fn('JSEvaluateScript',[P,P,P,P,c_int,P])
source=Path('EduMaroc-Connecte.html').read_text().split('<script>')[1].split('</script>')[0]
code="""const elements={},document={getElementById:id=>elements[id]??={},addEventListener(){},body:{removeAttribute(){},style:{setProperty(){}}}}
const TextEncoder=class{},TextDecoder=class{}
const window={scrollTo(){}}
"""+source+"""
function check(test,name){if(!test)throw Error(name)}
for(let role of ['parent','eleve','direction','surveillance','enseignant']){
 data={role,site:'agdal'}
 let home=home47()
 check(home.includes('Transferts')===['parent','eleve','direction'].includes(role),'transfert '+role)
 check(home.includes('Doublons')===['surveillance','direction'].includes(role),'fusion '+role)
 check(home.includes('documents')||role!=='eleve','E32')
 const admin=role==='direction'
 let r={enfants:[],rows:[{nom:'<svg>',titre:'Essai',versions:[],journal:[],etat:'draft'}]}
 let doc=docs47(r,admin)
 check(!doc.includes('<svg>') && doc.includes('&lt;svg>'),'échappement')
 check(doc.includes('Archiver')===admin,'archiver')
 let t=trans47({...r,site:'sale',rows:[{etat:'transmis',journal:[],origine:'agdal',destination:'sale'}]},admin)
 check(t.includes('Accepter')===admin,'acceptation')
 let a={id:1,nom:'Test',matricule:'A'},b={...a,id:2,matricule:'B'}
 check(fusion47({historique:[],rows:[{a,b,score:100}]},admin).includes('Fusionner les fiches')===admin,'fusion')
}
true;
"""
error=P()
run(ctx,string(code.encode()),None,None,1,byref(error))
if error.value:
 msg=fn('JSValueToStringCopy',[P,P,P])(ctx,error,None)
 from ctypes import create_string_buffer
 buf=create_string_buffer(2048)
 fn('JSStringGetUTF8CString',[P,c_char_p,c_size_t],c_size_t)(msg,buf,len(buf))
 raise ValueError(buf.value.decode())
print('JavaScriptCore · 5 profils, 3 vues et échappement OK')
