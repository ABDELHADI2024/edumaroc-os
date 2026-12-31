from pathlib import Path
import json
layout=Path('layout').read_text().replace('Atlas • Espace mobile','EduMaroc • Assiduité connectée').replace('</style>','nav button{flex:1;font-size:.85em;padding:9px 4px}button:disabled{opacity:.6}.line b{overflow-wrap:anywhere;max-width:100%}textarea{resize:vertical}article form label{width:100%;margin:12px 0}input[type=file]{padding:9px;font-size:13px}article form button{width:100%}</style>')
cfg=json.loads(Path('supabase/config.json').read_text())
assert cfg['key'].startswith('sb_publishable_')
Path('EduMaroc-Connecte.html').write_text(layout+'const cfg='+json.dumps(cfg)+';\n'+Path('connected.js').read_text()+'\n</script></body></html>')
