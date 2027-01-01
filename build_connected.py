from pathlib import Path
import json
layout=Path('layout').read_text().replace('Atlas • Espace mobile','EduMaroc • Espace scolaire').replace('</style>','nav button{flex:1;font-size:.85em;padding:9px 4px}button:disabled{opacity:.6}.line b{overflow-wrap:anywhere;max-width:100%}textarea{resize:vertical}article form label{width:100%;margin:12px 0}input[type=file]{padding:9px;font-size:13px}article form button{width:100%}summary{cursor:pointer;font-weight:700;padding:8px 0}fieldset{min-width:0;border:1px solid #dce5ee;border-radius:14px;margin:12px 0}legend{font-weight:700;color:var(--a)}.ins button{margin:5px 0}article,summary,section{overflow-wrap:anywhere}.ins input,.ins select{min-width:0}.ins input[type=file]{width:100%}.hero small{color:inherit}</style>')
cfg=json.loads(Path('supabase/config.json').read_text())
assert cfg['key'].startswith('sb_publishable_')
Path('EduMaroc-Connecte.html').write_text(layout+'const cfg='+json.dumps(cfg)+';\n'+'\n'.join(Path(n+'.js').read_text() for n in ['connected','excel','cycle','finalisation','inscriptions'])+'\n</script></body></html>')
