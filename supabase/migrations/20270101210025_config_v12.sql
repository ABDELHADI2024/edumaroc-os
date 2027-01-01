-- V12 · Personnalisation, permissions et délégations avancées.
-- Étend le socle V4.2.1. Rôles locaux, permissions granulaires, délégations datées, identité visuelle.
begin;
create schema if not exists edu_cfg12;
revoke all on schema edu_cfg12 from public,anon,authenticated;
grant usage on schema edu_cfg12 to authenticated;

create table edu_cfg12.modules (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 pole text not null check(pole in ('scolarite','pedagogie','communication','finance','services','rh','administration')),
 module text not null, sous_module text,
 fonctionnalite text not null, dependances text[] not null default '{}',
 version text not null default '1.0', actif boolean not null default true,
 unique(site,module,sous_module,fonctionnalite)
);

create table edu_cfg12.roles (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 nom text not null check(length(nom) between 2 and 80),
 base_role text not null check(base_role in ('direction','secretariat','enseignant','surveillance','parent','eleve')),
 actif boolean not null default true,
 date_debut date not null default current_date, date_fin date,
 unique(site,nom)
);

create table edu_cfg12.role_permissions (
 role bigint not null references edu_cfg12.roles on delete cascade,
 action text not null check(action in ('consulter','creer','modifier','valider','publier','exporter','annuler','supprimer','deleguer')),
 portee text not null check(portee in ('etablissement','classe','matiere','enfant','equipe','annee','periode')),
 unique(role,action,portee)
);

create table edu_cfg12.role_assignments (
 id bigint generated always as identity primary key,
 role bigint not null references edu_cfg12.roles on delete cascade,
 profil text references edu_demo.profils,
 portee text not null check(portee in ('etablissement','classe','matiere','enfant','equipe','annee','periode')),
 valeur text not null,
 date_debut date not null default current_date, date_fin date,
 actif boolean not null default true
);

create table edu_cfg12.identity_visuelle (
 site text not null references edu_demo.sites,
 logo_url text, couleur_primaire text check(couleur_primaire ~ '^#[0-9A-Fa-f]{6}$'),
 couleur_secondaire text check(couleur_secondaire ~ '^#[0-9A-Fa-f]{6}$'),
 langue text not null default 'fr', format_matricule text,
 numerotacao_facture text,
 primary key(site)
);

create table edu_cfg12.audit12 (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, acteur text not null references edu_demo.profils,
 action text not null, cible text, motif text, instant timestamptz not null default clock_timestamp()
);

alter table edu_cfg12.modules enable row level security;
alter table edu_cfg12.roles enable row level security;
alter table edu_cfg12.role_permissions enable row level security;
alter table edu_cfg12.role_assignments enable row level security;
alter table edu_cfg12.identity_visuelle enable row level security;
alter table edu_cfg12.audit12 enable row level security;
revoke all on edu_cfg12.modules,edu_cfg12.roles,edu_cfg12.role_permissions,edu_cfg12.role_assignments,edu_cfg12.identity_visuelle,edu_cfg12.audit12 from public,anon,authenticated;

create schema if not exists edu_interne12;
revoke all on schema edu_interne12 from public,anon,authenticated;
grant usage on schema edu_interne12 to authenticated;

create function edu_interne12.config(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; r edu_cfg12.roles%rowtype;
 motif text:=nullif(btrim(payload->>'motif'),'');
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if p.fonction<>'direction' then raise exception 'Direction requise';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'modules',coalesce((select jsonb_agg(to_jsonb(z) order by z.pole,z.module) from edu_cfg12.modules z where z.site=p.site),'[]'),
   'roles',coalesce((select jsonb_agg(to_jsonb(z)||jsonb_build_object('permissions',coalesce((select jsonb_agg(action) from edu_cfg12.role_permissions rp where rp.role=z.id),'[]'))) from edu_cfg12.roles z where z.site=p.site and z.actif),'[]'),
   'assignations',coalesce((select jsonb_agg(to_jsonb(z) order by z.date_debut desc) from edu_cfg12.role_assignments z where z.role in (select id from edu_cfg12.roles where site=p.site)),'[]'),
   'identite',coalesce((select to_jsonb(z) from edu_cfg12.identity_visuelle z where z.site=p.site),'{}'));
 end if;
 if p.fonction<>'direction' then raise exception 'Personnalisation réservée à la direction';end if;
 if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
 if op='creer_role' then
  if payload->>'nom' is null then raise exception 'Nom du rôle requis';end if;
  insert into edu_cfg12.roles(site,nom,base_role,date_debut,date_fin)
  values(p.site,payload->>'nom',coalesce(payload->>'base_role','surveillance'),coalesce(nullif(payload->>'date_debut','')::date,current_date),nullif(payload->>'date_fin','')::date)
  returning * into r;
 elsif op='ajouter_permission' then
  select * into r from edu_cfg12.roles where id=ref and site=p.site for update;
  if r.id is null then raise exception 'Rôle introuvable';end if;
  insert into edu_cfg12.role_permissions(role,action,portee)
  values(r.id,payload->>'action',payload->>'portee')
  on conflict do nothing;
 elsif op='attribuer_role' then
  if not exists(select from edu_cfg12.roles where id=ref and site=p.site and actif) or not exists(select from edu_demo.profils where id=payload->>'profil' and site=p.site and id<>p.id and fonction<>'super_admin') then raise exception 'Délégation refusée';end if;
  insert into edu_cfg12.role_assignments(role,profil,portee,valeur,date_debut,date_fin)
  values(ref,payload->>'profil',payload->>'portee',payload->>'valeur',
   coalesce(nullif(payload->>'date_debut','')::date,current_date),nullif(payload->>'date_fin','')::date);
 elsif op='suspendre_role' then
  update edu_cfg12.roles set actif=false,date_fin=coalesce(nullif(payload->>'date_fin','')::date,current_date)
  where id=ref and site=p.site ;
  if not found then raise exception 'Rôle introuvable';end if;
 elsif op='activer_module' then
  if payload->>'module' is null then raise exception 'Module requis';end if;
  insert into edu_cfg12.modules(site,pole,module,sous_module,fonctionnalite,version,actif)
  values(p.site,payload->>'pole',payload->>'module',nullif(payload->>'sous_module',''),payload->>'fonctionnalite',coalesce(payload->>'version','1.0'),true)
  on conflict(site,module,sous_module,fonctionnalite) do update set actif=excluded.actif,version=excluded.version;
 elsif op='maj_identite' then
  insert into edu_cfg12.identity_visuelle(site,logo_url,couleur_primaire,couleur_secondaire,langue,format_matricule,numerotacao_facture)
  values(p.site,nullif(payload->>'logo_url',''),nullif(payload->>'couleur_primaire',''),nullif(payload->>'couleur_secondaire',''),
   coalesce(payload->>'langue','fr'),nullif(payload->>'format_matricule',''),nullif(payload->>'numerotacao_facture',''))
  on conflict(site) do update set logo_url=excluded.logo_url,couleur_primaire=excluded.couleur_primaire,couleur_secondaire=excluded.couleur_secondaire,langue=excluded.langue,format_matricule=excluded.format_matricule,numerotacao_facture=excluded.numerotacao_facture;
 else raise exception 'Opération refusée';end if;
 insert into edu_cfg12.audit12(site,acteur,action,cible,motif) values(p.site,p.id,op,coalesce(ref::text,payload->>'nom'),motif);
 return edu_interne12.config('lire',payload);
end;$$;
revoke all on function edu_interne12.config(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne12.config(text,jsonb) to authenticated;
create function public.edu_config12(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne12.config(op,payload);$$;
revoke all on function public.edu_config12(text,jsonb) from public,anon;
grant execute on function public.edu_config12(text,jsonb) to authenticated;
commit;
