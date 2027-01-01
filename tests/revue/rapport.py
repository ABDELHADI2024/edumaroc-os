from pathlib import Path
from html import escape
import base64
d=Path('docs/livraisons/REVUE')
h="""<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>EduMaroc OS · Revue V15</title>
<style>body{background:#f3f7fa;color:#163152;margin:4% auto;max-width:960px;font:16px/1.6 system-ui;padding:16px}header,article,details,figure{background:white;border-radius:18px;padding:24px;margin:14px 0}header{background:#123453;color:white}b{color:#ffd7a3}h2,summary{color:#067468}summary{cursor:pointer;font-weight:bold}pre{white-space:pre-wrap;overflow-wrap:anywhere}img{display:block;max-width:100%;max-height:850px;margin:auto}p{overflow-wrap:anywhere}</style>
<header>EDUMAROC OS &nbsp; / &nbsp; RECETTE V15 <h1>Production bloquée</h1><b>42 contrôles SQL réussis · 8 recettes historiques · 28 vues Chromium</b><br>PostgreSQL 17.6 isolé · Auth simulée · aucun déploiement</header><article>"""
for line in (d/'REPRISE.md').read_text().splitlines():
 if not line or line.startswith(('# ','```')):continue
 tag='h2' if line.startswith('##') else 'p'
 h+='<'+tag+'>'+escape(line.removeprefix('## ').replace('**',''))+'</'+tag+'>'
h+='</article><h2>Captures de recette</h2>'
for f,title in [('planning','Parent · planning'),('notes','Élève · notes'),('audit','Direction · audit'),('saas','Plateforme · catalogue')]:
 h+=f'<figure><figcaption>{title}</figcaption><img alt="{title}" src="data:image/png;base64,'+base64.b64encode(Path('evidence/'+f+'15.png').read_bytes()).decode()+'"></figure>'
for f in ['preuves.txt','branches.json']:
 h+='<details><summary>'+f+'</summary><pre>'+escape((d/f).read_text())+'</pre></details>'
Path('Rapport-EduMaroc-V15.html').write_text(h+'</html>')
