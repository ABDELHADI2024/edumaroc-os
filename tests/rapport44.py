from pathlib import Path
from base64 import b64encode
def capture(name,title):
 src=b64encode(Path('evidence/'+name+'.png').read_bytes()).decode()
 return f'<section><h2>{title}</h2><img alt="{title}" src="data:image/png;base64,{src}"></section>'
Path('Rapport-EduMaroc-V44.html').write_text("""<!doctype html><html lang=fr><meta charset=utf-8><meta name=viewport content="width=device-width, initial-scale=1"><title>EduMaroc · Recette V4.4</title>
<style>body{margin:auto;max-width:920px;padding:5%;background:#f0f6fa;color:#102945;font:16px/1.55 system-ui}header,section{padding:22px;border-radius:18px;background:white;margin-bottom:18px}header{background:#102945;color:white}b{color:#008073}h1,h2{line-height:1.2}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(330px,100%),1fr));gap:15px}img{width:100%}</style>
<header>EDUMAROC OS　 /　 1er janvier 2027<h1>Personnalisation et santé</h1>Recette de développement · Chromium et Supabase · Données fictives</header>
<section><b>5 étapes réussies dans Chromium</b>
<ol><li>Direction Agdal ouvre les options. Santé est absente de l’accueil de Salé.</li><li>Un parent transmet une déclaration. La direction sans droit médical ne voit pas le champ Allergies.</li><li>Le parent accorde puis retire une autorisation. La capture précède le retrait.</li><li>Le référent retrouve la déclaration, consigne un incident et le clôture.</li><li>Le parent demande une attestation. Le référent valide. Le parent voit la décision après actualisation.</li></ol>
<p>Les vues santé de la direction, du parent et du référent ont été contrôlées sans débordement horizontal à 390, 768 et 1 440 pixels.</p>
<b>3 suites SQL réussies</b><p>Familles, socle et santé. Les essais couvrent notamment le retrait de l’accès familial, la séparation des droits d’urgence et de lecture médicale, et le refus du module inactif.</p>
<b>Contrôles complémentaires</b><p>160 pages contrôlées, cinq profils simulés, structure des modèles, logo, couleur et essais Massar synthétiques en français et en arabe.</p>
<p>Limites · Aucun appel réel, appareil iOS ou Android physique, audit de sécurité de production ou validation officielle Massar. Le relais HTTPS du test utilise le projet Supabase de développement.</p></section><main>"""+capture('modules','01 · Direction à Agdal')+capture('sante','02 · Parent à Agdal')+'</main></html>')
