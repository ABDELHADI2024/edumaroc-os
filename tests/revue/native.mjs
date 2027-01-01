// Uniquement pour une instance PostgreSQL locale jetable créée par la recette.
import pg from 'pg'
import fs from 'node:fs'
export async function native(){
 const c=new pg.Client({host:'127.0.0.1',port:55479,database:'postgres',user:'postgres',password:fs.readFileSync(process.env.QA_LOCAL_PASSWORD_FILE,'utf8').trim()})
 await c.connect()
 if((await c.query("select count(*)::int n from pg_namespace where nspname not in ('public','information_schema') and nspname not like 'pg_%'")).rows[0].n)throw Error('Instance non vide')
 console.log((await c.query('select version() v')).rows[0].v)
 return {exec:q=>c.query(q),query:(q,p)=>c.query(q,p),close:()=>c.end(),async transaction(fn){
  await c.query('begin')
  try{const result=await fn(c);await c.query('commit');return result}
  catch(e){await c.query('rollback');throw e}
 }}
}
