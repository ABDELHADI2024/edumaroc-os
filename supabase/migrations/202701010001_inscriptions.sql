-- V3.1 : extension des dossiers existants
alter table edu_demo.sites add column champs text[] not null default '{}',
 add column pieces text[] not null default '{"Acte de naissance"}',
 add column secretaire text references edu_demo.profils;
alter table edu_demo.candidatures alter column parent drop not null,
 drop constraint candidatures_etat_check,
 add constraint candidatures_etat_check check(etat in ('brouillon','envoye','complement','verifie','admis','refuse','inscrit')),
 add column fiche jsonb not null default '{}',
 add column pieces text[] not null default '{}',
 add column champs text[] not null default '{}',
 add column origine bigint references edu_demo.candidatures,
 add column famille uuid not null default gen_random_uuid();
create unique index dossier_an on edu_demo.candidatures(site,annee,lower(enfant),naissance,coalesce(parent,fiche->>'tel'));
create unique index dossier_suite on edu_demo.candidatures(origine) where origine is not null;
create unique index dossier_massar on edu_demo.candidatures(site,annee,upper(btrim(fiche->>'massar'))) where nullif(btrim(fiche->>'massar'),'') is not null;
create table edu_demo.invitations(code uuid primary key default gen_random_uuid(),site text references edu_demo.sites not null,fin timestamptz not null default now()+interval '72 hours');
create table edu_demo.suivi(id bigint references edu_demo.candidatures,version int,acteur text,etat text,motif text,date_action timestamptz default now(),primary key(id,version));
alter table edu_demo.invitations enable row level security;
alter table edu_demo.suivi enable row level security;
revoke all on edu_demo.invitations,edu_demo.suivi from public,anon,authenticated;
revoke execute on function public.edu_candidature(text,jsonb) from authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('edu-inscriptions','edu-inscriptions',false,5242880,array['application/pdf','image/jpeg','image/png']);
create function edu_demo.document_ok(path text,depot boolean) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils p join edu_demo.sites s on s.id=p.site
 join edu_demo.candidatures d on d.site=p.site
 where p.auth_id=auth.uid() and (p.id=d.parent or (d.etat<>'brouillon' and (p.fonction='direction' or s.secretaire=p.id)))
 and split_part(path,'/',1)=d.id::text and split_part(path,'/',2) in (select i::text from generate_subscripts(d.pieces,1)i)
 and path ~ '^[0-9]+/[0-9]+/[0-9a-f-]{36}[.](pdf|jpg|png)$'
 and (not depot or (p.id=d.parent and d.etat in ('brouillon','complement','envoye')) or
 ((p.fonction='direction' or s.secretaire=p.id) and d.etat in ('envoye','complement','admis'))))
$$;
revoke all on function edu_demo.document_ok(text,boolean) from public,anon;
grant execute on function edu_demo.document_ok(text,boolean) to authenticated;
create policy inscription_depot on storage.objects for insert to authenticated with check(bucket_id='edu-inscriptions' and edu_demo.document_ok(name,true));
create policy inscription_lecture on storage.objects for select to authenticated using(bucket_id='edu-inscriptions' and edu_demo.document_ok(name,false));

create function edu_demo.creer(site_id text,profil text,x jsonb,statut text,frere bigint default null,source_id bigint default null)
returns bigint language plpgsql security definer set search_path='' as $$
declare s edu_demo.sites%rowtype; f uuid; a text:='2027/2028'; ref bigint;
begin
 select * into strict s from edu_demo.sites where id=site_id;
 if jsonb_typeof(x) is distinct from 'object' or length(x::text)>12000 or coalesce(length(btrim(x->>'enfant')),0) not between 2 and 100
 or coalesce((x->>'naissance')::date between '2000-01-01' and current_date,false)=false
 or nullif(btrim(x->>'niveau'),'') is null or length(x->>'niveau')>40
 or coalesce(x->>'tel','') !~ '^[+0-9 ()-]{8,22}$' or nullif(btrim(concat(x->>'pere',x->>'mere',x->>'tuteur')),'') is null
 then raise exception 'Vérifiez enfant, date, niveau, responsable et téléphone';end if;
 if frere is not null then
  select famille into strict f from edu_demo.candidatures where id=frere and site=site_id and parent=profil;
 end if;
 if source_id is not null then
  select famille, (left(annee,4)::int+1)::text||'/'||(right(annee,4)::int+1)::text into strict f,a from edu_demo.candidatures
  where site=site_id and id=source_id and etat='inscrit' and parent is not distinct from profil;
 end if;
 insert into edu_demo.candidatures(site,parent,annee,enfant,naissance,niveau,etat,fiche,champs,pieces,origine,famille)
 values(site_id,profil,a,regexp_replace(btrim(x->>'enfant'),'[[:space:]]+',' ','g'),(x->>'naissance')::date,btrim(x->>'niveau'),statut,x,s.champs,s.pieces,source_id,coalesce(f,gen_random_uuid())) returning id into ref;
 insert into edu_demo.suivi(id,version,acteur,etat) values(ref,1,profil,statut);
 return ref;
end;$$;
revoke all on function edu_demo.creer(text,text,jsonb,text,bigint,bigint) from public,anon,authenticated;

create function public.edu_invitation(code_invite uuid,fiche jsonb default null) returns jsonb
language plpgsql security definer set search_path='' as $$
declare s edu_demo.sites%rowtype;
begin
 select s1.* into s from edu_demo.invitations i join edu_demo.sites s1 on s1.id=i.site where i.code=code_invite and i.fin>now() for update of i;
 if s.id is null then raise exception 'Invitation indisponible ou expirée';end if;
 if fiche is null then return jsonb_build_object('nom',s.nom,'champs',s.champs,'pieces',s.pieces);end if;
 delete from edu_demo.invitations where code=code_invite;
 return jsonb_build_object('id',edu_demo.creer(s.id,null,fiche,'envoye'));
exception when unique_violation then raise exception 'Dossier en double. Contactez le secrétariat.';
end;$$;
revoke all on function public.edu_invitation(uuid,jsonb) from public;
grant execute on function public.edu_invitation(uuid,jsonb) to anon,authenticated;

create function public.edu_inscription(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;s edu_demo.sites%rowtype;d edu_demo.candidatures%rowtype;
 admin boolean; agent boolean; famille boolean; x jsonb:=payload->'fiche'; msg text:=nullif(btrim(payload->>'motif'),''); code uuid; v jsonb; ref bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 select * into strict s from edu_demo.sites where id=p.site;
 admin:=p.fonction='direction';agent:=admin or coalesce(s.secretaire=p.id,false);famille:=p.fonction='parent';
 if not (agent or famille) then raise exception 'Aucune délégation pour les inscriptions'; end if;
 if op='config' and admin then
  if payload->>'agent'<>'' and not exists(select 1 from edu_demo.profils where site=s.id and id=payload->>'agent' and fonction in ('surveillance','enseignant','secretariat')) then raise exception 'Agent invalide';end if;
  update edu_demo.sites set secretaire=nullif(payload->>'agent',''),champs=array(select distinct btrim(z) from jsonb_array_elements_text(payload->'champs')z where btrim(z)<>'' order by 1),
   pieces=array(select distinct btrim(z) from jsonb_array_elements_text(payload->'pieces')z where btrim(z)<>'' order by 1)
   where id=s.id returning * into s;
  if cardinality(s.champs)>20 or cardinality(s.pieces)>15 or length(payload::text)>3000 then raise exception 'Configuration trop longue'; end if;
 elsif op='inviter' and agent then
  insert into edu_demo.invitations(site) values(s.id) returning invitations.code into code;
 elsif op='import' and agent then
  if jsonb_array_length(payload->'rows') not between 1 and 200 then raise exception 'Import limité à 200 lignes';end if;
  for v in select * from jsonb_array_elements(payload->'rows') loop
   perform edu_demo.creer(s.id,null,v,'envoye');
  end loop;
 elsif op in ('brouillon','envoye') and famille and payload->>'id' is null then
  ref:=edu_demo.creer(s.id,p.id,x,op,(payload->>'frere')::bigint);
 elsif op is distinct from 'lire' then
  select * into d from edu_demo.candidatures where id=(payload->>'id')::bigint and site=s.id and
   ((famille and parent=p.id) or (agent and etat<>'brouillon')) for update;
  if d.id is null or d.version is distinct from (payload->>'version')::int then raise exception 'Dossier indisponible ou modifié. Actualisez.';end if;
  if op='renouveler' and d.etat='inscrit' and (famille or (agent and d.parent is null)) then
   ref:=edu_demo.creer(s.id,d.parent,(d.fiche-'extra')||jsonb_build_object('niveau',payload->>'niveau'),case when famille then 'brouillon' else 'envoye' end,null,d.id);
  else
   if (famille and d.etat in ('brouillon','complement') and op in ('envoye','brouillon')) or
    (agent and d.parent is null and d.etat in ('envoye','complement') and op='envoye') then
    if jsonb_typeof(x) is distinct from 'object' or length(x::text)>12000 or coalesce(length(btrim(x->>'enfant')),0) not between 2 and 100
    or coalesce((x->>'naissance')::date between '2000-01-01' and current_date,false)=false or nullif(btrim(x->>'niveau'),'') is null
    or coalesce(x->>'tel','') !~ '^[+0-9 ()-]{8,22}$' or nullif(btrim(concat(x->>'pere',x->>'mere',x->>'tuteur')),'') is null then raise exception 'Fiche incomplète';end if;
    update edu_demo.candidatures set enfant=regexp_replace(btrim(x->>'enfant'),'[[:space:]]+',' ','g'),naissance=(x->>'naissance')::date,niveau=btrim(x->>'niveau'),fiche=x where id=d.id;
   elsif agent and op in ('verifie','complement') and (d.etat='envoye' or (op='complement' and d.etat='admis' and d.fiche='{}'::jsonb)) then
    if op='complement' and msg is null then raise exception 'Précisez le complément attendu';end if;
   elsif admin and op in ('admis','refuse','complement') and d.etat='verifie' then
    if op<>'admis' and msg is null then raise exception 'Motif requis';end if;
   elsif admin and op='inscrit' and d.etat='admis' then null;
   else raise exception 'Étape indisponible';end if;
   if op in ('inscrit','verifie') then
    if d.fiche='{}'::jsonb then raise exception 'Demandez une mise à jour de la fiche';end if;
    if exists(select 1 from generate_subscripts(d.pieces,1)i where not exists(select 1 from storage.objects o where o.bucket_id='edu-inscriptions' and o.name like d.id||'/'||i||'/%' and (o.metadata->>'size')::bigint>0)) then raise exception 'Pièces obligatoires manquantes';end if;
   end if;
   update edu_demo.candidatures set etat=op,motif=left(msg,500),version=version+1,modifie=now() where id=d.id returning * into d;
   insert into edu_demo.suivi(id,version,acteur,etat,motif) values(d.id,d.version,p.id,op,d.motif);
  end if;
 end if;
 return jsonb_build_object('admin',admin,'agent',agent,'code',code,'champs',s.champs,'pieces',s.pieces,'delegue',case when admin then s.secretaire end,
 'agents',case when admin then (select jsonb_agg(jsonb_build_object('id',id,'nom',fonction)) from edu_demo.profils where site=s.id and fonction in ('surveillance','enseignant','secretariat')) end,
 'rows',coalesce((select jsonb_agg((to_jsonb(c)-'site'-'parent')||jsonb_build_object('externe',c.parent is null,
 'documents',(select jsonb_object_agg(split_part(o.name,'/',2),o.name order by o.created_at) from storage.objects o where o.bucket_id='edu-inscriptions' and o.name like c.id||'/%'),
 'journal',(select jsonb_agg(jsonb_build_object('etat',j.etat,'date',j.date_action,'motif',j.motif) order by j.version) from edu_demo.suivi j where j.id=c.id))
 order by c.modifie desc) from edu_demo.candidatures c where c.site=s.id and ((famille and c.parent=p.id) or (agent and c.etat<>'brouillon'))),'[]'::jsonb));
exception when unique_violation then raise exception 'Doublon détecté. Aucune modification enregistrée.';
end;$$;
revoke all on function public.edu_inscription(text,jsonb) from public,anon;
grant execute on function public.edu_inscription(text,jsonb) to authenticated;
