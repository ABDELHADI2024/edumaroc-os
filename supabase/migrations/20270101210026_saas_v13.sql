-- V13 · Super Admin, clients et abonnements.
-- Console plateforme distincte des espaces scolaires. Aucun accès métier automatique.
begin;
create schema if not exists edu_saas13;
revoke all on schema edu_saas13 from public,anon,authenticated;
grant usage on schema edu_saas13 to authenticated;

create table edu_saas13.administrateurs(id text primary key,auth_id uuid not null unique references auth.users,actif boolean not null default true);
alter table edu_saas13.administrateurs enable row level security;
revoke all on edu_saas13.administrateurs from public,anon,authenticated;
create table edu_saas13.clients (
 id bigint generated always as identity primary key,
 nom text not null check(length(nom) between 2 and 120),
 type_client text not null check(type_client in ('ecole','groupe')),
 logo_url text, couleur_primaire text, couleur_secondaire text,
 actif boolean not null default true, created_at timestamptz not null default now()
);

create table edu_saas13.sites (
 id bigint generated always as identity primary key,
 client bigint not null references edu_saas13.clients,
 nom text not null check(length(nom) between 2 and 120),
 code text not null,
 responsable_initial text references edu_demo.profils,
 actif boolean not null default true,
 unique(client,code)
);

create table edu_saas13.abonnements (
 id bigint generated always as identity primary key,
 client bigint not null references edu_saas13.clients,
 plan text not null check(plan in ('decouverte','standard','premium')),
 modules text[] not null default '{}',
 date_debut date not null default current_date, date_fin date,
 etat text not null default 'actif' check(etat in ('actif','suspendu','resilie')),
 created_at timestamptz not null default now()
);

create table edu_saas13.offres_catalogue (
 pole text not null check(pole in ('scolarite','pedagogie','communication','finance','services','rh','administration')),
 module text not null, dependances text[] not null default '{}',
 limite text, disponible boolean not null default true,
 primary key(pole,module)
);

create table edu_saas13.facturation_saas (
 id bigint generated always as identity primary key,
 client bigint not null references edu_saas13.clients,
 reference text not null unique, periode text not null,
 montant_cents bigint not null check(montant_cents>=0),
 etat text not null default 'simule' check(etat in ('simule','impaye','payé','annule')),
 echeance date,
 note text check(length(note)<=500),
 created_at timestamptz not null default now()
);

create table edu_saas13.activation (
 site bigint not null references edu_saas13.sites,
 actif boolean not null default false,
 actif_le timestamptz, acteur text references edu_saas13.administrateurs,
 primary key(site)
);

alter table edu_saas13.clients enable row level security;
alter table edu_saas13.sites enable row level security;
alter table edu_saas13.abonnements enable row level security;
alter table edu_saas13.offres_catalogue enable row level security;
alter table edu_saas13.facturation_saas enable row level security;
alter table edu_saas13.activation enable row level security;
revoke all on edu_saas13.clients,edu_saas13.sites,edu_saas13.abonnements,edu_saas13.offres_catalogue,edu_saas13.facturation_saas,edu_saas13.activation from public,anon,authenticated;

create schema if not exists edu_interne13;
revoke all on schema edu_interne13 from public,anon,authenticated;
grant usage on schema edu_interne13 to authenticated;

create function edu_saas13.est_super_admin() returns boolean
language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_saas13.administrateurs p where p.auth_id=auth.uid() and p.actif and not exists(select from edu_demo.profils where auth_id=auth.uid()));
$$;
revoke all on function edu_saas13.est_super_admin() from public,anon,authenticated;
grant execute on function edu_saas13.est_super_admin() to authenticated;

create function edu_interne13.saas(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_saas13.administrateurs%rowtype; c edu_saas13.clients%rowtype; s edu_saas13.sites%rowtype;
 motif text:=nullif(btrim(payload->>'motif'),'');
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_saas13.administrateurs where auth_id=auth.uid() and edu_saas13.est_super_admin();
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('admin',true,
   'clients',coalesce((select jsonb_agg(to_jsonb(z) order by z.nom) from edu_saas13.clients z),'[]'),
   'sites',coalesce((select jsonb_agg(to_jsonb(z)||jsonb_build_object('client_nom',cl.nom) order by cl.nom,z.nom) from edu_saas13.sites z join edu_saas13.clients cl on cl.id=z.client),'[]'),
   'abonnements',coalesce((select jsonb_agg(to_jsonb(z) order by z.date_debut desc) from edu_saas13.abonnements z),'[]'),
   'offres',coalesce((select jsonb_agg(to_jsonb(z) order by z.pole,z.module) from edu_saas13.offres_catalogue z),'[]'),
   'facturation_saas',coalesce((select jsonb_agg(to_jsonb(z) order by z.created_at desc) from edu_saas13.facturation_saas z),'[]'),
   'activation',coalesce((select jsonb_agg(to_jsonb(z) order by z.site) from edu_saas13.activation z),'[]'));
 end if;
 if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
 if op='creer_client' then
  if payload->>'nom' is null or payload->>'type_client' is null then raise exception 'Nom et type requis';end if;
  insert into edu_saas13.clients(nom,type_client,logo_url,couleur_primaire,couleur_secondaire)
  values(payload->>'nom',payload->>'type_client',nullif(payload->>'logo_url',''),nullif(payload->>'couleur_primaire',''),nullif(payload->>'couleur_secondaire',''))
  returning * into c;
 elsif op='creer_site' then
  if payload->>'client' is null or payload->>'nom' is null or payload->>'code' is null then raise exception 'Client, nom et code requis';end if;
  if nullif(payload->>'responsable_initial','') is not null then raise exception 'Attribuez le responsable après vérification du site';end if;
  insert into edu_saas13.sites(client,nom,code,responsable_initial)
  values((payload->>'client')::bigint,payload->>'nom',payload->>'code',nullif(payload->>'responsable_initial',''))
  returning * into s;
 elsif op='creer_abonnement' then
  if payload->>'client' is null or payload->>'plan' is null then raise exception 'Client et plan requis';end if;
  insert into edu_saas13.abonnements(client,plan,modules,date_debut,date_fin,etat)
  values((payload->>'client')::bigint,payload->>'plan',coalesce(string_to_array(payload->>'modules',','),'{}')::text[],
   coalesce(nullif(payload->>'date_debut','')::date,current_date),nullif(payload->>'date_fin','')::date,'actif');
 elsif op='creer_responsable' then
  if ref is null then raise exception 'Site requis';end if;
  if not exists(select from edu_demo.profils q join edu_saas13.sites a on a.code=q.site where a.id=ref and q.fonction='direction' and q.id=payload->>'responsable_initial') then raise exception 'Responsable hors site';end if;
  update edu_saas13.sites set responsable_initial=payload->>'responsable_initial' where id=ref returning * into s;
  if not found then raise exception 'Site introuvable';end if;
 elsif op='activer_site' then
  if ref is null then raise exception 'Site requis';end if;
  update edu_saas13.sites set actif=true where id=ref;
  insert into edu_saas13.activation(site,actif,actif_le,acteur)
  values(ref,true,now(),p.id)
  on conflict(site) do update set actif=true,actif_le=now(),acteur=p.id;
 elsif op='suspendre_site' then
  if ref is null then raise exception 'Site requis';end if;
  update edu_saas13.sites set actif=false where id=ref returning * into s;
  if not found then raise exception 'Site introuvable';end if;
  update edu_saas13.activation set actif=false where site=ref;
 else raise exception 'Opération refusée';end if;
 return edu_interne13.saas('lire',payload);
end;$$;
revoke all on function edu_interne13.saas(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne13.saas(text,jsonb) to authenticated;
create function public.edu_saas(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne13.saas(op,payload);$$;
revoke all on function public.edu_saas(text,jsonb) from public,anon;
grant execute on function public.edu_saas(text,jsonb) to authenticated;
-- Profil de plateforme indépendant, sans accès au registre d'une école.
create function edu_interne13.contexte() returns jsonb language plpgsql stable security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;
begin
 if auth.uid() is null then raise exception 'Connexion requise';end if;
 if edu_saas13.est_super_admin() then return jsonb_build_object('role','super_admin');end if;
 select * into p from edu_demo.profils where auth_id=auth.uid();
 if not found then return '{}'::jsonb;end if;
 return jsonb_build_object('role',p.fonction,
 'eleves',coalesce((select jsonb_agg(jsonb_build_object('id',f.id,'nom',f.nom,'annee',f.annee,'classe',u.classe,'payeur',case when p.fonction='direction' then
 (select jsonb_agg(jsonb_build_object('id',a.profil,'nom',a.nom)) from edu_demo.adultes42 a join edu_demo.liens42 l on l.adulte=a.id where l.enfant=f.id and edu_demo.actif42(l) and 'finance'=any(l.droits) and a.profil is not null) end) order by f.nom)
 from edu_demo.fiches47 f join edu_demo.parcours41 u on u.dossier=f.dossier
 where f.site=p.site and not f.archive and f.sortie is null and (edu_demo.enfant_ok(p,f.id) or edu_demo.enfant_ok(p,f.id,'gestion') or
 p.fonction='enseignant' and exists(select from edu_org51.affectations a where a.classe=u.classe and a.enseignant=p.id and a.actif and not a.archive))),'[]'),
 'classes',coalesce((select jsonb_agg(jsonb_build_object('id',h.id,'nom',h.nom,'annee',h.annee,'niveau',h.niveau)) from edu_demo.classes32 h where h.site=p.site and (p.fonction='direction' or exists(select from edu_org51.affectations a where a.classe=h.id and a.enseignant=p.id and a.actif and not a.archive))),'[]'));
end;$$;
create function public.edu_contexte() returns jsonb language sql stable security invoker set search_path='' as $$select edu_interne13.contexte();$$;
revoke all on function public.edu_contexte(),edu_interne13.contexte() from public,anon;
grant execute on function public.edu_contexte(),edu_interne13.contexte() to authenticated;
commit;
