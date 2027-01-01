import {PGlite} from '@electric-sql/pglite'
import fs from 'node:fs'
export const db=process.env.QA_LOCAL_PASSWORD_FILE?await (await import('./native.mjs')).native():new PGlite()
const file=path=>fs.readFileSync(path,'utf8')
export async function init(){
await db.exec(`create role anon;create role authenticated;create role service_role bypassrls;
create schema auth;create schema storage;
create table auth.users(id uuid primary key default gen_random_uuid(),email text,created_at timestamptz default now(),email_confirmed_at timestamptz);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid $$;
grant usage on schema auth,storage to authenticated,anon;
create table storage.buckets(id text primary key,name text, public boolean,file_size_limit bigint,allowed_mime_types text[]);
create table storage.objects(id uuid primary key default gen_random_uuid(),bucket_id text,name text,owner_id text,metadata jsonb,created_at timestamptz default now());
alter table storage.objects enable row level security;grant select,insert,update,delete on storage.objects to authenticated;
`+file('supabase/demo.sql')+`insert into auth.users(email,email_confirmed_at) select email,now() from edu_demo.profils;
update edu_demo.profils p set auth_id=a.id from auth.users a where a.email=p.email;`)
const dir='supabase/migrations/'
for(let f of fs.readdirSync(dir).filter(f=>f.endsWith('.sql')).sort()){
 let s=file(dir+f)
 try{await db.exec(s);console.log('OK',f)}catch(e){console.log('FAIL',f,e.message,e.where,s.slice(Math.max(0,e.position-60),Number(e.position)+60));process.exit(1)}
}
await db.exec(file('tests/demo44.sql')+file('tests/demo47.sql'))
}
if(process.argv[1].endsWith('db.mjs'))init().catch(e=>{console.log(e.message,e.where);process.exit(1)})
