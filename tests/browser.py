"""Rejouer la recette sur une origine locale temporaire avec un profil vierge."""
from pathlib import Path
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
from threading import Thread
from playwright.sync_api import sync_playwright,expect
from functools import partial
root=Path(__file__).resolve().parents[1]
out=root/'evidence'
out.mkdir(exist_ok=True)
server=ThreadingHTTPServer(('127.0.0.1',0),partial(SimpleHTTPRequestHandler,directory=str(root)))
Thread(target=server.serve_forever,daemon=True).start()
try:
 with sync_playwright() as pw:
  browser=pw.chromium.launch()
  for width in (390,1280):
   page=browser.new_page(viewport={'width':width,'height':844})
   page.set_default_timeout(5000)
   def role(label):
    page.get_by_label('Changer de rôle').select_option(label=label)
   def click(t):
    page.get_by_text(t,exact=True).click()
   def see(t):
    expect(page.get_by_text(t,exact=True).first).to_be_visible()
   def shot(n):
    page.screenshot(path=out/f'{width}-{n}.png',full_page=True)
   try:
    page.goto(f'http://127.0.0.1:{server.server_port}/EduMaroc-Assiduite.html')
    role('Enseignant')
    click('Enregistrer')
    see('Complétez chaque ligne avant l’envoi.')
    click('Tous présents')
    page.get_by_label('État Lina Amrani').select_option(label='Absent')
    click('Enregistrer')
    see('Appel verrouillé')
    shot('appel')
    role('Parent')
    see('Mes absences')
    expect(page.get_by_role('main')).not_to_contain_text('10 h')
    role('Vie scolaire')
    page.get_by_role('link',name='Lina Amrani · À contrôler').click()
    click('Valider la décision')
    see('Aucun dossier pour ce filtre.')
    role('Parent')
    page.get_by_role('link',name='Absence · 04/01/2027 · 10 h').click()
    click('Justifier')
    page.get_by_role('main').get_by_role('combobox').select_option(label='Transport')
    page.get_by_label('Explication').fill('Test fictif V2 : bus retardé.')
    click('Transmettre à la vie scolaire')
    see('En attente de traitement')
    role('Élève')
    see('En attente de traitement')
    role('Vie scolaire')
    page.get_by_role('link',name='Lina Amrani · En attente').click()
    see('Transport · Test fictif V2 : bus retardé.')
    click('Valider la décision')
    see('Aucun dossier pour ce filtre.')
    role('Élève')
    page.get_by_role('link',name='Absence · 04/01/2027 · 10 h').click()
    see('Cours')
    see('Justifié')
    expect(page.get_by_role('main')).not_to_contain_text('bus retardé')
    shot('eleve')
    role('Direction')
    see('Bilan d’assiduité')
    page.reload()
    see('2 h')
    shot('direction')
    page.get_by_label('Classe fictive').select_option(label='École Al Manar · 6e B')
    see('1 h')
    page.get_by_label('Classe fictive').select_option(label='Groupe Atlas · 2AC A')
    see('Lina Amrani · 3 événement(s)')
    print('OK',width)
   except Exception:
    shot('echec')
    raise
   finally:
    page.close()
  browser.close()
finally:
 server.shutdown()
