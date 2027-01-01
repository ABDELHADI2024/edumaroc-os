-- Extension du socle documentaire edu_documents déjà installé sur DEV.
-- Les références documentaires sont isolées par site, y compris dans un groupe.
revoke all on public.edu_doc_memberships,public.edu_doc_student_links,public.edu_documents,
 public.edu_document_versions,public.edu_document_events,public.edu_doc_categories from public,anon,authenticated;
create table edu_demo.mouv46(
 id uuid primary key default gen_random_uuid(), origine text references edu_demo.sites not null,
 destination text references edu_demo.sites not null, enfant bigint not null,dossier bigint references edu_demo.cycle32 not null,
 cible bigint unique references edu_demo.cycle32, auteur text references edu_demo.profils not null,
 motif text not null, depart date not null, etat text not null default 'demandé',
 fin timestamptz not null default clock_timestamp()+interval '14 days', version int not null default 1,
 foreign key(origine,enfant) references edu_demo.identites41(site,id),check(origine<>destination));
create unique index ouvert46 on edu_demo.mouv46(enfant) where etat not in ('annulé','refusé','confirmé','expiré');
create table edu_demo.unions47(
 id uuid primary key default gen_random_uuid(),site text not null, principal bigint not null,secondaire bigint not null,
 cree timestamptz default now(), annule timestamptz, foreign key(site,principal) references edu_demo.identites41(site,id),
 foreign key(site,secondaire) references edu_demo.identites41(site,id),check(principal<>secondaire));
create unique index unique47 on edu_demo.unions47(secondaire) where annule is null;
create table edu_demo.trace47(id bigint generated always as identity primary key,ref uuid not null,
 acteur text references edu_demo.profils not null, etape text not null,motif text,instant timestamptz default clock_timestamp());
alter table edu_demo.mouv46 enable row level security;
alter table edu_demo.unions47 enable row level security;
alter table edu_demo.trace47 enable row level security;
revoke all on edu_demo.mouv46,edu_demo.unions47,edu_demo.trace47 from public,anon,authenticated;
create view edu_demo.fiches47 as
 select distinct on(i.id) i.id,i.site,i.matricule,i.archive,i.version,
 coalesce(i.corrections->>'enfant',u.enfant) nom,coalesce((i.corrections->>'naissance')::date,u.naissance) naissance,
 u.annee,u.niveau,u.groupe,u.dossier,u.eleve,u.parent,u.sortie
 from edu_demo.identites41 i join edu_demo.parcours41 u on i.id=u.identite
 order by i.id,u.annee desc,u.dossier desc;
create view edu_demo.acces45 as
 select f.id,f.site,p.id profil,p.auth_id, 'parent' relation,'legal'=any(l.droits) legal,'documents'=any(l.droits) docs
 from edu_demo.fiches47 f join edu_demo.liens42 l on f.id=l.enfant and l.site=f.site
 join edu_demo.adultes42 a on a.id=l.adulte and a.site=f.site
 join edu_demo.profils p on p.id=a.profil and p.fonction='parent' and p.site=f.site
 where edu_demo.actif42(l) and not f.archive and f.sortie is null
 union all select f.id,f.site,p.id,p.auth_id,'student',false,true from edu_demo.fiches47 f
 join edu_demo.profils p on p.id=f.eleve and p.site=f.site and p.fonction='eleve'
 where not f.archive and f.sortie is null;
revoke all on edu_demo.fiches47,edu_demo.acces45 from public,anon,authenticated;
-- Recalcul à partir des comptes vérifiés. Les droits courants restent obligatoires à chaque lecture.
create function edu_demo.lier45() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into public.edu_doc_memberships(user_id,school_id,site_id,role)
 select p.auth_id,p.site,p.site,case p.fonction when 'eleve' then 'student' when 'enseignant' then 'teacher' when 'surveillance' then 'student_life' else p.fonction end
 from edu_demo.profils p join auth.users a on a.id=p.auth_id where a.email_confirmed_at is not null
 on conflict do nothing;
 insert into public.edu_doc_student_links(user_id,school_id,student_ref,relationship)
 select auth_id,site,id::text,relation from edu_demo.acces45 where docs and auth_id is not null
 on conflict do nothing;
 return null;
end;$$;
revoke all on function edu_demo.lier45() from public,anon,authenticated;
create trigger sync45 after insert or update on edu_demo.profils for each statement execute function edu_demo.lier45();
create trigger sync45 after insert or update on edu_demo.liens42 for each statement execute function edu_demo.lier45();
create trigger sync45 after insert or update on edu_demo.adultes42 for each statement execute function edu_demo.lier45();
create trigger sync45 after update of eleve,confirmation on edu_demo.cycle32 for each statement execute function edu_demo.lier45();
update edu_demo.profils set auth_id=auth_id where false;
create function edu_demo.permis45(d public.edu_documents) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils p join public.edu_doc_memberships m on m.user_id=p.auth_id and m.active
 and m.site_id=p.site and m.school_id=p.site
 where p.auth_id=auth.uid() and d.school_id=p.site and d.site_id=p.site and d.confidentiality<>'medical' and
 ((p.fonction='direction' and m.role='direction') or
 (d.status='published' and d.confidentiality='internal' and exists(
 select 1 from edu_demo.acces45 a join public.edu_doc_student_links l on l.user_id=a.auth_id
 and l.school_id=a.site and l.student_ref=a.id::text and l.relationship=a.relation and l.active
 where a.profil=p.id and a.docs and a.id::text=d.student_ref and a.site=d.site_id and m.role=a.relation))));
$$;
create function edu_demo.objet45(path text,depot boolean) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from public.edu_documents d where d.school_id=split_part(path,'/',1) and d.id::text=split_part(path,'/',2)
 and edu_demo.permis45(d) and case when depot then
 d.status in ('draft','published') and path ~ '^[^/]+/[^/]+/[a-f0-9-]{36}$' and exists(select 1 from edu_demo.profils where auth_id=auth.uid() and fonction='direction')
 else exists(select 1 from public.edu_document_versions v where v.document_id=d.id and v.storage_path=path and
 (v.id=d.current_version_id or exists(select 1 from edu_demo.profils where auth_id=auth.uid() and fonction='direction'))) end);
$$;
revoke all on function edu_demo.permis45(public.edu_documents),edu_demo.objet45(text,boolean) from public,anon,authenticated;
grant execute on function edu_demo.objet45(text,boolean) to authenticated;
drop policy edu_documents_storage_delete on storage.objects;
drop policy edu_documents_storage_update on storage.objects;
drop policy edu_documents_storage_select on storage.objects;
drop policy edu_documents_storage_insert on storage.objects;
create policy lecture45 on storage.objects for select to authenticated using(bucket_id='edu-documents' and edu_demo.objet45(name,false));
create policy depot45 on storage.objects for insert to authenticated with check(bucket_id='edu-documents' and edu_demo.objet45(name,true));
create function edu_demo.garde47() returns trigger language plpgsql set search_path='' security definer as $$
begin
 if not new.archive and exists(select from edu_demo.unions47 where secondaire=new.id and annule is null)
 then raise exception 'Annulez d’abord la fusion';end if;
 return new;
end;$$;
revoke all on function edu_demo.garde47() from public,anon,authenticated;
create trigger garde47 before update on edu_demo.identites41 for each row execute function edu_demo.garde47();
create schema edu_interne47;
create function edu_interne47.dossiers47(mode text,op text,x jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; d public.edu_documents%rowtype; t edu_demo.mouv46%rowtype; f edu_demo.fiches47%rowtype;
 g edu_demo.fiches47%rowtype; z edu_demo.unions47%rowtype; h edu_demo.classes32%rowtype; admin boolean;
 motif text:=nullif(btrim(x->>'motif'),''); ref uuid:=(x->>'ref')::uuid; k bigint; v uuid; obj jsonb; resultat jsonb; action text;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 admin:=p.fonction='direction';
 if op is null or mode is null or length(x::text)>4500 then raise exception 'Requête invalide';end if;
 if mode='docs' and p.fonction in ('parent','eleve','direction') then
 if op='creer' and admin then
  select * into strict f from edu_demo.fiches47 where site=p.site and id=(x->>'enfant')::bigint and not archive and sortie is null;
  insert into public.edu_documents(school_id,site_id,scope,student_ref,title,confidentiality)
   values(p.site,p.site,'student',f.id::text,btrim(x->>'titre'),case when x->>'interne'='on' then 'restricted' else 'internal' end) returning * into d;
  if not edu_demo.permis45(d) then raise exception 'Accès refusé';end if;
  action:='created';
 elsif op<>'lire' then
  select * into d from public.edu_documents a where a.id=ref and edu_demo.permis45(a) for update;
  if d.id is null then raise exception 'Document indisponible';end if;
  if op='ouvrir' then
   select id into strict v from public.edu_document_versions where document_id=d.id and id=(x->>'version')::uuid and (admin or id=d.current_version_id);
   action:='downloaded';
  elsif not admin then raise exception 'Accès refusé';
  elsif op='version' and d.status in ('draft','published') then
   if d.current_version_id is distinct from (x->>'precedent')::uuid then raise exception 'Version modifiée, actualisez';end if;
   select metadata into strict obj from storage.objects where bucket_id='edu-documents' and name=x->>'path'
    and owner_id=auth.uid()::text and edu_demo.objet45(name,true);
   if obj->>'mimetype' is null or obj->>'size' is null then raise exception 'Fichier invalide';end if;
   update public.edu_document_versions set is_current=false where document_id=d.id;
   insert into public.edu_document_versions(document_id,school_id,storage_path,original_name,mime_type,size_bytes,version_no,is_current)
   values(d.id,p.site,x->>'path',left(x->>'nom',180),obj->>'mimetype',(obj->>'size')::bigint,
    (select count(*)+1 from public.edu_document_versions where document_id=d.id),true) returning id into v;
   update public.edu_documents set current_version_id=v,status='draft',updated_by=auth.uid(),updated_at=clock_timestamp() where id=d.id;
   action:='version_added';
  else
   action:=case when op='publier' and d.status='draft' and d.current_version_id is not null and d.confidentiality='internal' then 'published'
    when op='archiver' and d.status in ('draft','published') then 'archived'
    when op='corbeille' and d.status<>'deleted' then 'deleted'
    when op='restaurer' and d.status in ('deleted','archived') then 'restored' end;
   if action is null or d.status is distinct from x->>'etat' or d.current_version_id is distinct from (x->>'precedent')::uuid then raise exception 'Transition impossible, actualisez';end if;
   update public.edu_documents set status=case when action='restored' then 'draft' else action end,
    archived_at=case when action='archived' then now() end,deleted_at=case when action='deleted' then now() end,
    deleted_by=case when action='deleted' then auth.uid() end,updated_at=clock_timestamp(),updated_by=auth.uid() where id=d.id;
  end if;
 end if;
 if action is not null then
  insert into public.edu_document_events(document_id,school_id,actor_id,event_type,details) values(d.id,p.site,auth.uid(),action,jsonb_build_object('version',v));
 end if;
 select jsonb_build_object('ref',d.id,'rows',coalesce(jsonb_agg(jsonb_build_object('id',a.id,'titre',a.title,'nom',b.nom,'etat',a.status,'courant',a.current_version_id,'prive',a.confidentiality='restricted',
 'versions',coalesce((select jsonb_agg(jsonb_build_object('id',w.id,'n',w.version_no,'path',w.storage_path,'nom',w.original_name) order by w.version_no desc)
 from public.edu_document_versions w where w.document_id=a.id and (admin or w.id=a.current_version_id)),'[]'),
 'journal',case when admin then (select jsonb_agg(e.event_type order by e.id desc) from public.edu_document_events e where e.document_id=a.id) end) order by a.updated_at desc),'[]'))
 into resultat from public.edu_documents a join edu_demo.fiches47 b on b.id::text=a.student_ref and b.site=a.site_id where edu_demo.permis45(a);

 elsif mode='trans' and p.fonction in ('parent','direction','eleve') then
 if op<>'lire' then
  if motif is null or length(motif)>300 then raise exception 'Motif requis';end if;
  if op='demander' and p.fonction='parent' and x->>'accord'='on' then
   select * into strict f from edu_demo.fiches47 where id=(x->>'enfant')::bigint and site=p.site and not archive and sortie is null;
   perform 1 from edu_demo.identites41 where id=f.id and not archive for update;
   if not found or not exists(select from edu_demo.acces45 where profil=p.id and id=f.id and legal)
    or not exists(select from edu_demo.profils where site=x->>'destination' and fonction='direction' and auth_id is not null)
    or exists(select from edu_demo.transfert32 where dossier=f.dossier and (cible is not null or expiration>now()))
    or (x->>'depart')::date<current_date then raise exception 'Mandat, date ou destination indisponible';end if;
   update edu_demo.mouv46 set etat='expiré' where enfant=f.id and etat in ('demandé','transmis','accepté','validé') and fin<=now();
   if exists(select from edu_demo.mouv46 where enfant=f.id and etat in ('demandé','transmis','accepté','validé')) then raise exception 'Transfert déjà ouvert';end if;
   insert into edu_demo.mouv46(origine,destination,enfant,dossier,auteur,motif,depart)
   values(p.site,x->>'destination',f.id,f.dossier,p.id,motif,(x->>'depart')::date) returning * into t;
  else
   select * into t from edu_demo.mouv46 where id=ref and (admin and (origine=p.site or destination=p.site and etat<>'demandé') or auteur=p.id) for update;
   if t.id is null then raise exception 'Transfert indisponible';end if;
   if op='confirmer' and admin and t.destination=p.site and t.etat='confirmé' then return jsonb_build_object('deja',true);end if;
   if t.version is distinct from (x->>'version')::int or t.fin<=now() or t.etat in ('annulé','refusé','confirmé','expiré') then raise exception 'Transfert terminé ou modifié';end if;
   if op='annuler' and (p.id=t.auteur or admin and p.site=t.origine) then t.etat:='annulé';
   elsif op='refuser' and admin and (t.origine=p.site or t.etat='transmis') then t.etat:='refusé';
   else
    perform 1 from edu_demo.identites41 where id=t.enfant and not archive for update;
    perform 1 from edu_demo.cycle32 where dossier=t.dossier and sortie is null for update;
    select * into f from edu_demo.fiches47 where id=t.enfant and dossier=t.dossier and not archive and sortie is null;
    if not admin or f.id is null or not exists(select from edu_demo.acces45 where profil=t.auteur and id=t.enfant and legal)
     or exists(select from edu_demo.transfert32 where dossier=t.dossier and (cible is not null or expiration>now())) then raise exception 'Consentement ou inscription à vérifier';end if;
    if op='transmettre' and t.origine=p.site and t.etat='demandé' then t.etat:='transmis';
    elsif op='accepter' and t.destination=p.site and t.etat='transmis' then t.etat:='accepté';
    elsif op='valider' and t.origine=p.site and t.etat='accepté' then t.etat:='validé';
    elsif op='confirmer' and t.destination=p.site and t.etat='validé' then
     if current_date<t.depart then raise exception 'Date de départ non atteinte';end if;
     perform 1 from edu_demo.sites where id=p.site for update;
     select * into h from edu_demo.classes32 where id=(x->>'classe')::bigint and site=p.site and niveau=f.niveau and annee=f.annee for update;
     if h.id is null or (select count(*) from edu_demo.cycle32 where classe=h.id and sortie is null)>=h.capacite then raise exception 'Classe incompatible ou complète';end if;
     if exists(select from edu_demo.fiches47 where site=p.site and lower(nom)=lower(f.nom) and naissance=f.naissance)
     then raise exception 'Doublon potentiel à destination';end if;
     select edu_demo.creer(p.site,null,jsonb_build_object('enfant',f.nom,'naissance',f.naissance,'niveau',f.niveau,
      'tel',fiche->>'tel','tuteur',coalesce(nullif(fiche->>'tuteur',''),nullif(fiche->>'pere',''),fiche->>'mere')),'inscrit')
      into strict k from edu_demo.candidatures where id=f.dossier;
     update edu_demo.candidatures set annee=f.annee where id=k;
     update edu_demo.cycle32 set sortie=now() where dossier=f.dossier and sortie is null;
     if not found then raise exception 'Sortie déjà effectuée';end if;
     update edu_demo.cycle32 set classe=h.id,entree=f.dossier,matricule='AUTO',confirmation=now() where dossier=k;
     if not exists(select from edu_demo.parcours41 where dossier=k) then raise exception 'Échec de création';end if;
     t.cible:=k;t.etat:='confirmé';
    else raise exception 'Transition interdite';end if;
   end if;
   update edu_demo.mouv46 set etat=t.etat,cible=t.cible,version=version+1 where id=t.id;
  end if;
  insert into edu_demo.trace47(ref,acteur,etape,motif) values(t.id,p.id,t.etat,motif);
 end if;
 select jsonb_build_object('sites',(select jsonb_agg(jsonb_build_object('id',s.id,'nom',s.nom)) from edu_demo.sites s where s.id<>p.site and exists(select from edu_demo.profils where site=s.id and fonction='direction' and auth_id is not null)),
 'classes',case when admin then (select coalesce(jsonb_agg(to_jsonb(c)),'[]') from edu_demo.classes32 c where site=p.site) end,
 'rows',coalesce(jsonb_agg(jsonb_build_object('id',a.id,'nom',b.nom,'niveau',b.niveau,'annee',b.annee,'origine',a.origine,'destination',a.destination,'depart',a.depart,'version',a.version,
 'etat',case when a.fin<=now() and a.etat in ('demandé','transmis','accepté','validé') then 'expiré' else a.etat end,
 'journal',(select jsonb_agg(jsonb_build_object('etat',j.etape,'date',j.instant,'motif',case when p.fonction<>'eleve' then j.motif end) order by j.id desc) from edu_demo.trace47 j where j.ref=a.id)) order by a.fin desc),'[]'))
 into resultat from edu_demo.mouv46 a join edu_demo.fiches47 b on b.id=a.enfant
 where (admin and (a.origine=p.site or a.destination=p.site and a.version>1 and exists(select from edu_demo.trace47 jj where jj.ref=a.id and etape='transmis')))
 or (p.id=a.auteur and exists(select from edu_demo.liens42 l join edu_demo.adultes42 aa on aa.id=l.adulte where l.enfant=a.enfant and aa.profil=p.id and 'legal'=any(l.droits) and edu_demo.actif42(l)))
 or (p.fonction='eleve' and p.site=a.origine and b.eleve=p.id);
 elsif mode='fusion' and p.fonction in ('direction','surveillance') then
 if op<>'lire' then
  if not admin or motif is null or length(motif)>300 then raise exception 'Direction et motif requis';end if;
  perform 1 from edu_demo.sites where id=p.site for update;
  if op='fusionner' then
   perform 1 from edu_demo.identites41 where site=p.site and id in ((x->>'a')::bigint,(x->>'b')::bigint) order by id for update;
   select * into strict f from edu_demo.fiches47 where id=(x->>'a')::bigint and site=p.site and not archive and sortie is null;
   select * into strict g from edu_demo.fiches47 where id=(x->>'b')::bigint and site=p.site and not archive and sortie is null;
   if f.id=g.id or f.naissance<>g.naissance or lower(btrim(f.nom))<>lower(btrim(g.nom))
    or f.version is distinct from (x->>'va')::int or g.version is distinct from (x->>'vb')::int
    or f.parent is distinct from g.parent or f.eleve is distinct from g.eleve
    or exists(select from edu_demo.mouv46 where enfant in (f.id,g.id) and etat in ('demandé','transmis','accepté','validé') and fin>now())
    or exists(select from edu_demo.unions47 where principal=g.id and annule is null)
   then raise exception 'Dossiers incompatibles ou déjà modifiés';end if;
   insert into edu_demo.unions47(site,principal,secondaire) values(p.site,f.id,g.id) returning * into z;
   update edu_demo.identites41 set archive=true,version=version+1 where id=g.id;
  elsif op='defaire' then
   update edu_demo.unions47 set annule=now() where id=ref and site=p.site and annule is null and cree>now()-interval '7 days' returning * into z;
   if not found then raise exception 'Annulation indisponible';end if;
   update edu_demo.identites41 set archive=false,version=version+1 where id=z.secondaire;
  else raise exception 'Opération refusée';end if;
  insert into edu_demo.trace47(ref,acteur,etape,motif) values(z.id,p.id,op,motif);
 end if;
 select jsonb_build_object('rows',coalesce(jsonb_agg(jsonb_build_object('a',to_jsonb(a)-'parent'-'eleve','b',to_jsonb(b)-'parent'-'eleve',
 'score',case when lower(btrim(a.nom))=lower(btrim(b.nom)) then 100 else 60 end)),'[]'),
 'historique',(select coalesce(jsonb_agg(to_jsonb(m)||jsonb_build_object('journal',(select jsonb_agg(to_jsonb(j) order by j.id) from edu_demo.trace47 j where j.ref=m.id)) order by m.cree desc),'[]') from edu_demo.unions47 m where m.site=p.site))
 into resultat from edu_demo.fiches47 a join edu_demo.fiches47 b on a.site=b.site and a.id<b.id and a.naissance=b.naissance
 where a.site=p.site and not a.archive and not b.archive and a.sortie is null and b.sortie is null;
 else raise exception 'Accès refusé';end if;
 return resultat||jsonb_build_object('site',p.site,'enfants',(select coalesce(jsonb_agg(jsonb_build_object('id',b.id,'nom',b.nom||' · '||b.matricule) order by b.id desc),'[]')
 from edu_demo.fiches47 b where b.site=p.site and not b.archive and b.sortie is null and (admin or exists(select from edu_demo.acces45 a where a.id=b.id and a.profil=p.id and (mode='docs' and a.docs or mode='trans' and a.legal)))));
end;$$;
revoke all on function edu_interne47.dossiers47(text,text,jsonb) from public,anon;
grant execute on function edu_interne47.dossiers47(text,text,jsonb) to authenticated;
create function public.edu_dossiers(mode text,op text default 'lire',x jsonb default '{}') returns jsonb language sql security invoker set search_path='' as $$
select edu_interne47.dossiers47(mode,op,x);
$$;
revoke all on function public.edu_dossiers(text,text,jsonb) from public,anon;
grant usage on schema edu_interne47 to authenticated;
grant execute on function public.edu_dossiers(text,text,jsonb) to authenticated;
