from pathlib import Path
from io import BytesIO
import os
from openpyxl import Workbook
from playwright.sync_api import sync_playwright
def book(titre):
 b=Workbook()
 b.active.append(['Code Massar',titre,'الاسم الشخصي'])
 f=BytesIO()
 b.save(f)
 return dict(name='test.xlsx',mimeType='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',buffer=f.getvalue())
with sync_playwright() as pw:
 b=pw.chromium.launch(executable_path=os.getenv('CHROME'))
 p=b.new_page(viewport={'width':390,'height':844})
 p.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
 p.evaluate("()=>{$('screen').innerHTML=comparePanel33()}")
 p.click('summary')
 p.set_input_files('[name=modele]',book('Nom'))
 for titre,result in [('Nom','Structures identiques'),('Autre','colonne B')]:
  p.set_input_files('[name=candidat]',book(titre))
  p.click('form button')
  p.locator('#rapport33').filter(has_text=result).wait_for(timeout=5000)
  print(result,'OK')
 p.evaluate("""async()=>{
 let can=document.createElement('canvas');can.width=can.height=20;can.getContext('2d').fillRect(1,1,15,15)
 const f=new File([await new Promise(r=>can.toBlob(r))],'logo.png',{type:'image/png'})
 data={nom:'École fictive'}
 reg={charte:{couleur:'#123456',logo:await logo33(f)},rows:[{id:1,cycle:{nom:'A',matricule:'TEST-001'},enfant:'Test',annee:'2027/2028',niveau:'6e'}]}
 $('screen').innerHTML=btn('Certificat','print32(1,true)')
 }""")
 with p.expect_popup() as pop:p.click('main button')
 doc=pop.value
 doc.wait_for_function("document.images.length===1 && document.images[0].naturalWidth===20")
 assert doc.locator('h1').evaluate("e=>getComputedStyle(e).borderBottomColor")=='rgb(18, 52, 86)'
 print('Logo et couleur OK')
 b.close()
