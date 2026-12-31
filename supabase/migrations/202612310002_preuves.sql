alter table edu_demo.presences add column piece text, add column demande text, add column suite text;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('edu-preuves','edu-preuves',false,5242880,array['application/pdf','image/jpeg','image/png']);
create function edu_demo.preuve(chemin text, depot boolean) returns boolean
language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils p join edu_demo.presences r on r.site=p.site
 left join edu_demo.liens l on l.profil=p.id and l.site=r.site
 where p.auth_id=auth.uid() and r.publie and
 (p.fonction='parent' and l.numero=r.numero or not depot and p.fonction='surveillance')
 and case when depot then r.etat in ('attente','depose','refuse','complement')
 and chemin ~ ('^'||auth.uid()::text||'/'||r.id||'/'||r.version||'/[a-f0-9-]{36}[.](pdf|jpg|png)$')
 else r.piece=chemin end)
$$;
revoke all on function edu_demo.preuve(text,boolean) from public,anon;
grant execute on function edu_demo.preuve(text,boolean) to authenticated;
create policy edu_depot on storage.objects for insert to authenticated with check(bucket_id='edu-preuves' and edu_demo.preuve(name,true));
create policy edu_lecture on storage.objects for select to authenticated using(bucket_id='edu-preuves' and edu_demo.preuve(name,false));
create or replace function public.edu_assiduite(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; z edu_demo.presences%rowtype;
 a bigint; el int; n int; j date; h int; m int; t text; msg text:=btrim(coalesce(payload->>'texte','')); et text;
begin
 select * into p from edu_demo.profils where auth_id=auth.uid();
 if p.id is null then raise exception 'Profil non affecté'; end if;
 select numero into el from edu_demo.liens where profil=p.id and site=p.site;
 if length(msg)>700 then raise exception 'Message trop long'; end if;
 if op='appel' and p.fonction='enseignant' then
  j:=(payload->>'jour')::date;h:=(payload->>'heure')::int;
  if j is null or j not between date '2026-09-01' and date '2027-07-31' or extract(isodow from j)>5 or h is null or h not in (8,10,11,14,15) then raise exception 'Séance non valide'; end if;
  insert into edu_demo.appels(site,jour,heure,auteur) values(p.site,j,h,p.id) on conflict do nothing returning id into a;
  if a is null then raise exception 'Appel déjà transmis'; end if;
  for n in select numero from edu_demo.eleves where site=p.site loop
   m:=(payload->'lignes'->>n::text)::int;
   if m is null or m not between 0 and 60 then raise exception 'Appel incomplet'; end if;
   insert into edu_demo.presences(site,appel,numero,minutes,etat) values(p.site,a,n,m,case when m=0 then 'present' else 'controle' end) returning * into z;
   insert into edu_demo.journal values(z.id,1,p.id,z.etat,null,now());
  end loop;
 elsif op in ('corriger','rejeter','rectifier') then
  select * into z from edu_demo.presences r where r.id=(payload->>'id')::bigint and r.site=p.site and r.minutes>0 and r.etat<>'annule' and
  ((op='corriger' and p.fonction='enseignant' and exists(select 1 from edu_demo.appels c where c.id=r.appel and c.auteur=p.id) and r.demande is null)
   or (op<>'corriger' and p.fonction='surveillance' and r.demande is not null)) for update;
  if z.id is null or z.version is distinct from (payload->>'version')::int then raise exception 'Dossier indisponible ou modifié'; end if;
  if msg='' then raise exception 'Motif obligatoire'; end if;
  m:=(payload->>'minutes')::int;
  if op='rectifier' and (m is null or m not between 1 and 60 or m=z.minutes) then raise exception 'Indiquez une durée différente de 1 à 60 minutes'; end if;
  update edu_demo.presences set demande=case when op='corriger' then msg end,
   suite=case when op<>'corriger' then msg end, minutes=case when op='rectifier' then m else minutes end,
   version=version+1 where id=z.id returning * into z;
  insert into edu_demo.journal values(z.id,z.version,p.id,z.etat,op||' '||z.minutes||' min '||msg,now());
 elsif op in ('confirmer','annuler','justifier','accepter','refuser','completer') then
  if not ((p.fonction='parent' and op='justifier') or (p.fonction='surveillance' and op<>'justifier')) then raise exception 'Action non autorisée'; end if;
  select * into z from edu_demo.presences where id=(payload->>'id')::bigint and site=p.site and (p.fonction='surveillance' or (numero=el and publie)) for update;
  if z.id is null then raise exception 'Dossier indisponible'; end if;
  if z.version is distinct from (payload->>'version')::int then raise exception 'Version modifiée. Actualisez.'; end if;
  et:=case
   when op='confirmer' and z.etat='controle' then 'attente'
   when op='annuler' and z.etat not in ('present','annule') then 'annule'
   when op='justifier' and z.etat in ('attente','depose','refuse','complement') then 'depose'
   when op='accepter' and z.etat='depose' then 'accepte'
   when op='refuser' and z.etat='depose' then 'refuse'
   when op='completer' and z.etat='depose' then 'complement' end;
  if et is null then raise exception 'Transition indisponible'; end if;
  if op in ('justifier','annuler','refuser','completer') and msg='' then raise exception 'Motif obligatoire'; end if;
  if z.demande is not null and op not in ('annuler','justifier') then raise exception 'Traitez la correction en premier'; end if;
  if op='justifier' and payload->>'piece' is not null and not exists(
   select 1 from storage.objects o where o.bucket_id='edu-preuves' and o.name=payload->>'piece' and o.owner_id=auth.uid()::text and edu_demo.preuve(o.name,true)
   and split_part(o.name,'/',2)=z.id::text and (o.metadata->>'size')::int between 1 and 5242880
   and o.metadata->>'mimetype' in ('application/pdf','image/jpeg','image/png')) then raise exception 'Document non valide'; end if;
  update edu_demo.presences set piece=case when op='justifier' then coalesce(payload->>'piece',piece) else piece end,
   demande=case when op<>'annuler' then demande end,etat=et,version=version+1,publie=publie or op='confirmer',
   justification=case when op='justifier' then msg else justification end,
   reponse=case when op='justifier' then null else nullif(msg,'') end where id=z.id returning * into z;
  insert into edu_demo.journal values(z.id,z.version,p.id,et,nullif(msg,''),now());
 elsif op is distinct from 'lire' then raise exception 'Action non autorisée';
 end if;
 return jsonb_build_object('role',p.fonction,'site',p.site,'nom',(select nom from edu_demo.sites where id=p.site),
 'eleves',(select coalesce(jsonb_agg(jsonb_build_object('numero',s.numero,'nom',s.nom,'classe',s.classe) order by s.numero),'[]') from edu_demo.eleves s where s.site=p.site and (p.fonction in ('direction','surveillance','enseignant') or s.numero=el)),
 'lignes',(select coalesce(jsonb_agg(jsonb_build_object('id',r.id,'numero',r.numero,'jour',c.jour,'heure',c.heure,'minutes',r.minutes,'etat',r.etat,'version',r.version)
 || case when p.fonction in ('enseignant','surveillance') then jsonb_build_object('demande',r.demande,'suite',r.suite) else '{}'::jsonb end
 || case when p.fonction in ('parent','surveillance') then jsonb_build_object('piece',r.piece,'texte',r.justification,'reponse',r.reponse) else '{}'::jsonb end
 order by c.jour desc,c.heure desc,r.numero),'[]') from edu_demo.presences r join edu_demo.appels c on c.id=r.appel
 where r.site=p.site and (p.fonction='enseignant' and c.auteur=p.id or p.fonction='surveillance' and r.minutes>0 or p.fonction='direction' and r.publie and r.etat<>'annule' or p.fonction in ('parent','eleve') and r.numero=el and r.publie)));
end;$$;
revoke all on function public.edu_assiduite(text,jsonb) from public,anon,authenticated;
grant execute on function public.edu_assiduite(text,jsonb) to authenticated;
