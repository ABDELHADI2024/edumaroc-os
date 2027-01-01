import {db,init} from './db.mjs'
import fs from 'node:fs'
await init()
for(const n of [31,32,33,41,42,421,44,47]){
 try{
 const s=fs.readFileSync('tests/recette'+n+'.sql','utf8')
 if(!s.includes('rollback;'))throw Error('Transaction manquante')
 await db.exec(s)
 console.log('PASS historique',n)
 }catch(e){console.log('FAIL historique',n,e.message,e.where?.slice(0,200));await db.exec('rollback;');process.exitCode=1}
}
await db.close()
