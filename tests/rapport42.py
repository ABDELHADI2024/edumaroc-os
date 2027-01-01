from pathlib import Path
from base64 import b64encode
html="""<!doctype html><html lang=fr><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>EduMaroc · Familles et responsables</title><style>body{font:16px/1.6 system-ui;color:#102443;background:#edf2f7;margin:auto;max-width:940px;padding:20px}header,article,figure{background:white;border-radius:20px;padding:22px;margin:14px 0}header{background:#102443;color:white}h1{line-height:1.2}h2,figcaption{color:#08796d;font-weight:bold}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(310px,100%),1fr));gap:12px}img{width:100%;margin-top:14px;border-radius:15px}td,th{padding:9px 4px;border-bottom:1px solid #dae2ed;text-align:left}table{border-collapse:collapse;width:100%}</style>
<header>EDUMAROC OS　 /　 V4.2　 /　 1er janvier 2027<h1>Qui peut voir le dossier ou récupérer l’enfant ?</h1>Tests de développement · Comptes et élèves fictifs</header>
<article><h2>Parcours vérifié dans Chromium</h2>Les listes ont été affichées à 390, 768 et 1 440 pixels. Le parent et la direction d’Agdal ont vu cinq enfants. La direction de Salé n’en a vu aucun. Le contact d’urgence ajouté à Agdal ne disposait pas de bouton de remise. Il a ensuite été suspendu. Son nom est resté absent du portail de l’autre responsable.</article><main>"""
for file,title in [('famille','01 · Compte parent'),('direction','02 · Contrôle par la direction')]:
 html+='<figure><figcaption>'+title+'</figcaption><img alt="'+title+'" src="data:image/png;base64,'+b64encode(Path('evidence/'+file+'42.png').read_bytes()).decode()+'"></figure>'
Path('Rapport-EduMaroc-V42.html').write_text(html+"""</main><article><h2>Règles vérifiées en transaction SQL</h2><table><tr><th>Situation</th><th>Résultat observé</th></tr>
<tr><td>Famille multi-écoles</td><td>Deux écoles sur un compte, sans visibilité croisée des directions.</td></tr>
<tr><td>Payeur supplémentaire</td><td>Frais visibles, aucune classe, pièce ou consigne interne.</td></tr>
<tr><td>Parents séparés ou divorcés</td><td>Situation enregistrée indépendamment des autorisations.</td></tr>
<tr><td>Blocage, expiration et doublon</td><td>Remise refusée dans les trois cas. Remise acceptée après réactivation valide.</td></tr>
<tr><td>Suspension du titulaire</td><td>Retrait de la fiche dans les écrans famille, inscriptions et référentiel.</td></tr>
<tr><td>Registre d’assiduité rattaché</td><td>Lecture bloquée puis accordée après habilitation.</td></tr></table>
<p>Les scénarios SQL utilisent des identités fictives et sont annulés à la fin de la transaction. Les contrôles de régression du référentiel, de la carte scolaire et de l’export ont réussi.</p></article>
<article><h2>Portée du rapport</h2>Chromium a utilisé un relais HTTPS vers Supabase. Les essais ne couvrent pas les téléphones physiques ni les procédures réelles de sortie. Les droits doivent être vérifiés par le personnel à partir des justificatifs et consignes de l’école. Le logiciel n’établit pas l’autorité parentale. Aucun appel réel n’a été passé.</article></html>""")
