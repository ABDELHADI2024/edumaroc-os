alter table edu_demo.cycle32 add column delais jsonb not null default '{}';
create function public.edu_delai(dossier_id bigint,revision int,numero int,echeance date,raison text) returns boolean language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; d edu_demo.candidatures%rowtype;
begin
 perform pg_advisory_xact_lock(327001);
 select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
 select * into d from edu_demo.candidatures where id=dossier_id and site=p.site and version=revision and etat in ('envoye','verifie','admis','inscrit') for update;
 if d.id is null or d.pieces[numero] is null or echeance is null or echeance not between current_date and current_date+365 or coalesce(length(btrim(raison)),0) not between 2 and 500 then raise exception 'Vérifiez la date, la pièce et le motif';end if;
 update edu_demo.cycle32 set delais=delais||jsonb_build_object(numero::text,jsonb_build_object('fin',echeance)) where dossier=dossier_id and sortie is null;
 if not found then raise exception 'Dossier clôturé';end if;
 update edu_demo.candidatures set version=version+1,modifie=now() where id=dossier_id;
 insert into edu_demo.evenements33(site,dossier,acteur,action,details) values(p.site,dossier_id,p.id,'delai',jsonb_build_object('piece',d.pieces[numero],'motif',raison,'fin',echeance));
 return true;
end;$$;
revoke all on function public.edu_delai(bigint,int,int,date,text) from public,anon;
grant execute on function public.edu_delai(bigint,int,int,date,text) to authenticated;
create function edu_demo.depot_differe(path text) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils p join edu_demo.sites s on s.id=p.site join edu_demo.candidatures d on d.site=p.site join edu_demo.cycle32 v on v.dossier=d.id where p.auth_id=auth.uid() and (p.id=d.parent or p.fonction='direction' or p.id=s.secretaire)
 and d.etat in ('verifie','admis','inscrit') and v.sortie is null and v.delais?split_part(path,'/',2) and edu_demo.document_ok(path,false)
 and not exists(select 1 from storage.objects o where o.bucket_id='edu-inscriptions' and o.name like d.id||'/'||split_part(path,'/',2)||'/%'))
$$;
revoke all on function edu_demo.depot_differe(text) from public,anon;
grant execute on function edu_demo.depot_differe(text) to authenticated;
create policy piece_differee on storage.objects for insert to authenticated with check(bucket_id='edu-inscriptions' and edu_demo.depot_differe(name));
create or replace function edu_demo.edu_inscription(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;s edu_demo.sites%rowtype;d edu_demo.candidatures%rowtype;
 admin boolean; agent boolean; est_parent boolean; x jsonb:=payload->'fiche'; msg text:=nullif(btrim(payload->>'motif'),''); code uuid; v jsonb; ref bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 select * into strict s from edu_demo.sites where id=p.site;
 admin:=p.fonction='direction';agent:=admin or coalesce(s.secretaire=p.id,false);est_parent:=p.fonction='parent';
 if not (agent or est_parent) then raise exception 'Aucune délégation pour les inscriptions'; end if;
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
 elsif op in ('brouillon','envoye') and est_parent and payload->>'id' is null then
  ref:=edu_demo.creer(s.id,p.id,x,op,(payload->>'frere')::bigint);
 elsif op is distinct from 'lire' then
  select * into d from edu_demo.candidatures where id=(payload->>'id')::bigint and site=s.id and
   ((est_parent and parent=p.id) or (agent and etat<>'brouillon')) for update;
  if d.id is null or d.version is distinct from (payload->>'version')::int then raise exception 'Dossier indisponible ou modifié. Actualisez.';end if;
  if op='renouveler' and d.etat='inscrit' and (est_parent or (agent and d.parent is null)) then
   ref:=edu_demo.creer(s.id,d.parent,(d.fiche-'extra')||jsonb_build_object('niveau',payload->>'niveau'),case when est_parent then 'brouillon' else 'envoye' end,null,d.id);
  else
   if (est_parent and d.etat in ('brouillon','complement') and op in ('envoye','brouillon')) or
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
    if exists(select 1 from generate_subscripts(d.pieces,1)i where not exists(select 1 from edu_demo.cycle32 v where v.dossier=d.id and (v.delais->i::text->>'fin')::date>=current_date) and not exists(select 1 from storage.objects o where o.bucket_id='edu-inscriptions' and o.name like d.id||'/'||i||'/%' and (o.metadata->>'size')::bigint>0)) then raise exception 'Pièces obligatoires manquantes';end if;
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
 order by c.modifie desc) from edu_demo.candidatures c where c.site=s.id and ((est_parent and c.parent=p.id) or (agent and c.etat<>'brouillon'))),'[]'::jsonb));
exception when unique_violation then raise exception 'Doublon détecté. Aucune modification enregistrée.';
end;$$;
