-- Socle V4.2.1 · catalogue éditeur et configuration d'établissement
create table edu_demo.catalogue(
 code text primary key, nom text not null,pole text not null,version text not null,
 requis text[] not null default '{}',socle boolean not null default false);
insert into edu_demo.catalogue values
('inscriptions','Inscriptions','Administration','3.3','{}',true),
('eleves','Référentiel élèves','Scolarité','4.1','{inscriptions}',true),
('familles','Familles et sorties','Vie scolaire','4.2','{eleves}',true),
('assiduite','Assiduité','Vie scolaire','2.2','{}',false),
('demandes','Demandes personnalisées','Administration','4.2.1','{eleves}',false),
('sante','Santé et urgences','Vie scolaire','4.4','{eleves,familles}',false);
create table edu_demo.modules_site(site text references edu_demo.sites,code text references edu_demo.catalogue,
 inclus boolean not null default false, actif boolean not null default false,primary key(site,code),check(not actif or inclus));
insert into edu_demo.modules_site select s.id,m.code,true,m.code<>'sante' or s.id='agdal' from edu_demo.sites s cross join edu_demo.catalogue m;
create function edu_demo.nouveausite() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into edu_demo.modules_site select new.id,code,socle,socle from edu_demo.catalogue;
 return new;
end;$$;
create trigger modules_par_defaut after insert on edu_demo.sites for each row execute function edu_demo.nouveausite();
create table edu_demo.roles_site(id bigint generated always as identity primary key,site text not null references edu_demo.sites,
 nom text not null check(length(nom) between 2 and 60),droits text[] not null,
 unique(site,nom),unique(site,id),check(droits <@ array['traiter','sante_lire','sante_evenement','urgence']));
create table edu_demo.mandats_site(site text not null,role_id bigint,profil text references edu_demo.profils,primary key(role_id,profil),
 foreign key(site,role_id) references edu_demo.roles_site(site,id));
create table edu_demo.procedures_site(id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,nom text not null,revision int not null default 1,actif boolean not null default true,
 champs jsonb not null,etapes jsonb not null,unique(site,nom,revision));
create table edu_demo.demandes_site(id bigint generated always as identity primary key,
 modele bigint references edu_demo.procedures_site not null, auteur text not null references edu_demo.profils,
 eleve bigint not null references edu_demo.identites41,reponses jsonb not null,etape int not null default 0,
 etat text default 'ouverte' not null,version int not null default 1,trace jsonb not null default '[]',cree timestamptz default now());
create table edu_demo.audit_socle(id bigint generated always as identity primary key,site text references edu_demo.sites,
 acteur text references edu_demo.profils,action text,detail jsonb,instant timestamptz default now());
do $$declare t text;begin
 foreach t in array array['catalogue','modules_site','roles_site','mandats_site','procedures_site','demandes_site','audit_socle'] loop
 execute format('alter table edu_demo.%I enable row level security',t);
 execute format('revoke all on edu_demo.%I from public,anon,authenticated',t);
 end loop;
end;$$;
create function edu_demo.actif(s text,m text) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.modules_site z join edu_demo.catalogue c on z.code=c.code where z.site=s and z.code=m and z.actif and z.inclus
 and not exists(select 1 from unnest(c.requis) dep where not exists(select 1 from edu_demo.modules_site d where d.site=s and d.code=dep and d.actif and d.inclus)))
$$;
create function edu_demo.autorisations(u text,s text) returns text[] language sql stable security definer set search_path='' as $$
 select array(select distinct unnest(r.droits) from edu_demo.mandats_site a join edu_demo.roles_site r on r.id=a.role_id where a.profil=u and a.site=s)
$$;
create function edu_demo.garde_module() returns trigger language plpgsql set search_path='' as $$
begin
 if not new.actif and (exists(select 1 from edu_demo.catalogue where code=new.code and socle) or
 exists(select 1 from edu_demo.modules_site z join edu_demo.catalogue c on c.code=z.code where z.site=new.site and z.actif and new.code=any(c.requis))) then raise exception 'Module indispensable ou utilisé par un autre module';end if;
 if new.actif and exists(select 1 from edu_demo.catalogue c,unnest(c.requis) dep where code=new.code and not edu_demo.actif(new.site,dep)) then raise exception 'Dépendance manquante';end if;
 return new;
end;$$;
create trigger dependances before update on edu_demo.modules_site for each row execute function edu_demo.garde_module();
revoke all on function edu_demo.nouveausite(),edu_demo.actif(text,text),edu_demo.autorisations(text,text),edu_demo.garde_module() from public,anon,authenticated;

create function public.edu_options(op text default 'lire',payload jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;s text;nom_obj text:=btrim(payload->>'nom');v jsonb;rid bigint;acces text[];rev int; cible text:=payload->>'profil';
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction'; s:=p.site;
 if op<>'lire' then
 perform pg_advisory_xact_lock(hashtext('options-'||s));
 if op='module' then
  update edu_demo.modules_site set actif=(payload->>'actif')::boolean where site=s and code=payload->>'code' and inclus;
  if not found then raise exception 'Module non inclus dans votre abonnement';end if;
 elsif op='role' then
  acces:=array(select distinct jsonb_array_elements_text(payload->'droits'));
  if cardinality(acces)=0 then raise exception 'Sélectionnez un droit';end if;
  insert into edu_demo.roles_site(site,nom,droits) values(s,nom_obj,acces) returning id into rid;
 elsif op in ('attribuer','retirer') then
  rid:=(payload->>'role')::bigint;
  if not exists(select 1 from edu_demo.profils where id=cible and site=s and fonction in ('enseignant','surveillance','direction','secretariat')) or
    not exists(select 1 from edu_demo.roles_site where id=rid and site=s) then raise exception 'Personnel ou rôle indisponible';end if;
  if op='attribuer' then insert into edu_demo.mandats_site values(s,rid,cible) on conflict do nothing;
  else delete from edu_demo.mandats_site where site=s and role_id=rid and profil=cible;end if;
 elsif op='modele' and edu_demo.actif(s,'demandes') then
  if coalesce(length(nom_obj),0) not between 2 and 80 or coalesce(jsonb_array_length(payload->'champs'),0) not between 1 and 20 or coalesce(jsonb_array_length(payload->'etapes'),0) not between 1 and 10 or length(payload::text)>16000 then raise exception 'Modèle incomplet ou trop grand';end if;
  for v in select value from jsonb_array_elements(payload->'champs') loop
   if coalesce(length(btrim(v->>'nom')),0) not between 1 and 80 or coalesce(v->>'type','') not in ('texte','nombre','date','liste','case') or
   (v->>'type'='liste' and coalesce(jsonb_array_length(v->'choix'),0) not between 1 and 30) then raise exception 'Champ ou liste incorrecte';end if;
  end loop;
  for v in select value from jsonb_array_elements(payload->'etapes') loop
   if coalesce(length(btrim(v->>'nom')),0) not between 1 and 60 or not exists(select 1 from edu_demo.roles_site where site=s and id=(v->>'role')::bigint and 'traiter'=any(droits)) then raise exception 'Chaque statut doit avoir un rôle de traitement';end if;
  end loop;
  select coalesce(max(revision),0)+1 into rev from edu_demo.procedures_site where site=s and nom=nom_obj;
  update edu_demo.procedures_site set actif=false where site=s and nom=nom_obj;
  insert into edu_demo.procedures_site(site,nom,revision,champs,etapes) values(s,nom_obj,rev,payload->'champs',payload->'etapes');
 elsif op='publier' then
  select nom into strict nom_obj from edu_demo.procedures_site where site=s and id=(payload->>'id')::bigint;
  update edu_demo.procedures_site set actif=(id=(payload->>'id')::bigint and (payload->>'actif')::bool) where site=s and nom=nom_obj;
 else raise exception 'Action inconnue ou module inactif';end if;
 insert into edu_demo.audit_socle(site,acteur,action,detail) values(s,p.id,op,payload-'champs'-'etapes');
 end if;
 return jsonb_build_object('api',1,'modules',(select jsonb_agg(to_jsonb(c)||jsonb_build_object('inclus',z.inclus,'actif',z.actif) order by c.pole,c.nom) from edu_demo.catalogue c join edu_demo.modules_site z on z.site=s and z.code=c.code),
 'roles',coalesce((select jsonb_agg(to_jsonb(r)||jsonb_build_object('profils',array(select profil from edu_demo.mandats_site where role_id=r.id)) order by nom) from edu_demo.roles_site r where r.site=s),'[]'),
 'personnel',(select jsonb_agg(jsonb_build_object('id',id,'nom',fonction)) from edu_demo.profils where site=s and fonction in ('enseignant','surveillance','direction','secretariat')),
 'modeles',coalesce((select jsonb_agg(to_jsonb(t) order by id desc) from edu_demo.procedures_site t where t.site=s),'[]'),
 'journal',coalesce((select jsonb_agg(to_jsonb(z)) from (select * from edu_demo.audit_socle where site=s order by id desc limit 30)z),'[]'));
exception when unique_violation then raise exception 'Ce nom existe déjà';end;$$;

create function public.edu_demandes(op text default 'lire',payload jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;t edu_demo.procedures_site%rowtype;d edu_demo.demandes_site%rowtype;
 rid bigint;v jsonb;k int:=0;rep text;msg text:=nullif(btrim(payload->>'motif'),'');pers boolean; 
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if not edu_demo.actif(p.site,'demandes') then raise exception 'Module désactivé';end if;
 pers:=p.fonction='parent';
 if op='envoyer' and pers then
  select * into strict t from edu_demo.procedures_site where id=(payload->>'modele')::bigint and site=p.site and actif;
  rid:=(payload->>'eleve')::bigint;
  if not exists(select 1 from edu_demo.parcours41 u join edu_demo.identites41 i on i.id=u.identite where u.identite=rid and u.parent=p.id and u.sortie is null and not i.archive and edu_demo.gestion42(i.id,p.id)) then raise exception 'Enfant indisponible';end if;
  if jsonb_array_length(payload->'reponses') is distinct from jsonb_array_length(t.champs) then raise exception 'Réponses incomplètes';end if;
  for v in select value from jsonb_array_elements(t.champs) loop
   rep:=nullif(btrim(payload->'reponses'->>k),'');k:=k+1;
   if ((v->>'requis')::bool and (rep is null or v->>'type'='case' and rep<>'oui')) or length(rep)>600 or
    (rep is not null and case v->>'type' when 'liste' then not((v->'choix')?rep) when 'nombre' then rep !~ '^-?[0-9]+([.][0-9]+)?$' when 'date' then (rep::date)::text<>rep when 'case' then rep not in ('oui','non') else false end) then raise exception 'Vérifiez le champ %',v->>'nom';end if;
  end loop;
  insert into edu_demo.demandes_site(modele,auteur,eleve,reponses) values(t.id,p.id,rid,payload->'reponses');
 elsif op in ('valider','refuser') then
  select * into strict d from edu_demo.demandes_site where id=(payload->>'id')::bigint for update;
  select * into strict t from edu_demo.procedures_site where id=d.modele and site=p.site;
  if d.etat<>'ouverte' or d.version is distinct from (payload->>'version')::int or not exists(select 1 from edu_demo.mandats_site where site=p.site and profil=p.id and role_id=(t.etapes->d.etape->>'role')::bigint) or msg is null or length(msg)>500 then raise exception 'Étape indisponible ou motif absent';end if;
  update edu_demo.demandes_site set trace=trace||jsonb_build_array(jsonb_build_object('statut',t.etapes->d.etape->>'nom','action',op,'date',now(),'motif',msg,'acteur',p.id)),
   version=version+1,etape=etape+1,etat=case when op='refuser' then 'refusée' when etape+1=jsonb_array_length(t.etapes) then 'validée' else 'ouverte' end where id=d.id;
 elsif op<>'lire' then raise exception 'Action non autorisée';end if;
 return jsonb_build_object('parent',pers,
 'eleves',case when pers then coalesce((select jsonb_agg(z) from (select distinct on (u.identite) u.identite as id,coalesce(i.corrections->>'enfant',u.enfant) as nom from edu_demo.parcours41 u join edu_demo.identites41 i on i.id=u.identite where u.parent=p.id and not i.archive and u.sortie is null and edu_demo.gestion42(i.id,p.id) order by u.identite,u.annee desc)z),'[]') end,
 'modeles',coalesce((select jsonb_agg(to_jsonb(m)) from edu_demo.procedures_site m where site=p.site and actif and pers),'[]'),
 'rows',coalesce((select jsonb_agg(to_jsonb(a)||jsonb_build_object('titre',m.nom,'champs',m.champs,'revision',m.revision,'nom',i.matricule,'statut',coalesce(m.etapes->a.etape->>'nom',a.etat)) order by a.id desc)
 from edu_demo.demandes_site a join edu_demo.procedures_site m on m.id=a.modele join edu_demo.identites41 i on i.id=a.eleve
 where m.site=p.site and ((a.auteur=p.id and edu_demo.gestion42(i.id,p.id)) or (a.etat='ouverte' and exists(select 1 from edu_demo.mandats_site z where z.profil=p.id and z.role_id=(m.etapes->a.etape->>'role')::bigint)))),'[]'));
end;$$;

-- Conserver le point de connexion historique tout en désactivant son module.
alter function public.edu_assiduite(text,jsonb) rename to accueil42;
alter function public.accueil42(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.accueil42(text,jsonb) from public,anon,authenticated;
create function public.edu_assiduite(op text default 'lire',payload jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;r jsonb;mods jsonb;
begin
 select * into p from edu_demo.profils where auth_id=auth.uid();
 if p.id is null then raise exception 'Profil non affecté';end if;
 select jsonb_object_agg(code,edu_demo.actif(p.site,code)) into mods from edu_demo.catalogue;
 if (mods->>'assiduite')::bool then r:=edu_demo.accueil42(op,payload);
 elsif op='lire' then r:=jsonb_build_object('site',p.site,'role',p.fonction,'nom',(select nom from edu_demo.sites where id=p.site),'eleves','[]'::jsonb,'lignes','[]'::jsonb);
 else raise exception 'Assiduité désactivée';end if;
 return r||jsonb_build_object('api',1,'modules',mods,'droits',edu_demo.autorisations(p.id,p.site));
end;$$;
create function edu_demo.preuves_actives() returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils where auth_id=auth.uid() and edu_demo.actif(site,'assiduite'))
$$;
revoke all on function edu_demo.preuves_actives() from public,anon;
grant execute on function edu_demo.preuves_actives() to authenticated;
create policy module_presence on storage.objects as restrictive for all to authenticated using(bucket_id<>'edu-preuves' or edu_demo.preuves_actives()) with check(bucket_id<>'edu-preuves' or edu_demo.preuves_actives());
revoke all on function public.edu_assiduite(text,jsonb),public.edu_options(text,jsonb),public.edu_demandes(text,jsonb) from public,anon;
grant execute on function public.edu_assiduite(text,jsonb),public.edu_options(text,jsonb),public.edu_demandes(text,jsonb) to authenticated;
