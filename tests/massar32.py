"""Test local XLSX synthétique, sans connexion ni appel à Massar."""
from pathlib import Path
from playwright.sync_api import sync_playwright
from openpyxl import Workbook
from io import BytesIO
import os
with sync_playwright() as pw:
 b=pw.chromium.launch(executable_path=os.getenv('CHROME'))
 p=b.new_page(viewport={'width':390,'height':844})
 p.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
 p.evaluate("""()=>{reg={rows:[]};$('screen').innerHTML=excelPanel()}""")
 p.click('summary')
 for lang in ['fr','ar']:
  book=Workbook()
  w=book.active
  w.append(['Recette fictive'])
  w.append(['Code Massar','Nom','Prénom','Niveau','Date de naissance','Téléphone','Père'] if lang=='fr' else ['رمز مسار','النسب','الاسم الشخصي','المستوى','تاريخ الازدياد','الهاتف','اسم الأب'])
  for code in ['X000000001','x000000001','']:
   w.append([code,'Test','Nour','6e','04/03/2016','0600000000','Papa'])
  buf=BytesIO()
  book.save(buf)
  p.set_input_files('input[type=file]',dict(name='synthetique.xlsx',mimeType='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',buffer=buf.getvalue()))
  p.check('[name=strictMassar]')
  p.click('#cols32 button')
  p.wait_for_selector('#review:has-text("Code Massar en double")',timeout=5000)
  result=p.locator('#review').inner_text()
  assert 'Code Massar absent' in result and 'Test Nour' in result and '2016-03-04' in result and not p.locator('#review button').count(),result
  print(lang,'OK')
 b.close()
