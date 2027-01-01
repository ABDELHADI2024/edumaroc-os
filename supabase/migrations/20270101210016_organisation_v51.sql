-- V5.1 · Référentiels d'organisation scolaire.
-- Une seule source de vérité pour les classes (edu_demo.classes32) et les places (edu_demo.cycle32).
-- Listes administrables : ajouter, renommer, ordonner, archiver sans casser l'historique.
begin;
create schema if not exists edu_org51;
revoke all on schema edu_org51 from public, anon, authenticated;
grant usage on schema edu_org51 to authenticated;

create table edu_org51.calendriers (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 annee text not null check(annee ~ '^[0-9]{4}/[0-9]{4}$' and right(annee,4)::int=left(annee,4)::int+1),
 nom text not null check(length(trim(nom)) between 1 and 80),
 fuseau text not null default 'Africa/Casablanca' check(length(fuseau) between 3 and 64),
 debut date, fin date,
 courant boolean not null default false,
 actif boolean not null default true,
 created_at timestamptz not null default now(),
 unique(site,annee,nom),
 check(fin is null or debut is null or fin>=debut)
);
create index calendriers_site_annee_idx on edu_org51.calendriers(site,annee) where actif;

create table edu_org51.jours_ouvres (
 calendrier bigint not null references edu_org51.calendriers on delete cascade,
 jour_semaine int not null check(jour_semaine between 1 and 7),
 ouvert boolean not null default true,
 primary key(calendrier,jour_semaine)
);

create table edu_org51.referentiels (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 liste text not null check(liste in ('periode','cycle','niveau','filiere','option','batiment','salle','matiere','creneau','jour_ferie','groupe','sous_groupe')),
 code text not null check(length(trim(code)) between 1 and 40),
 libelle text not null check(length(trim(libelle)) between 1 and 120),
 ordre int not null default 0,
 parent_code text,
 capacite int check(capacite between 1 and 500),
 equipements text[] not null default '{}',
 actif boolean not null default true,
 archive boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(site,liste,code)
);
create index referentiels_liste_idx on edu_org51.referentiels(site,liste,ordre,id) where not archive;

create table edu_org51.journal51 (
 id bigint generated always as identity primary key,
 site text not null, acteur text not null references edu_demo.profils,
 liste text not null, ref bigint, action text not null, motif text,
 instant timestamptz not null default clock_timestamp()
);
create index journal51_site_idx on edu_org51.journal51(site,id desc);

alter table edu_org51.calendriers enable row level security;
alter table edu_org51.jours_ouvres enable row level security;
alter table edu_org51.referentiels enable row level security;
alter table edu_org51.journal51 enable row level security;
revoke all on edu_org51.calendriers,edu_org51.jours_ouvres,edu_org51.referentiels,edu_org51.journal51 from public,anon,authenticated;

create schema if not exists edu_interne51;
revoke all on schema edu_interne51 from public,anon,authenticated;
grant usage on schema edu_interne51 to authenticated;

create function edu_interne51.organisation(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype;
 r edu_org51.referentiels%rowtype;
 c edu_org51.calendriers%rowtype;
 nature text:=payload->>'liste';
 code text:=nullif(btrim(payload->>'code'),'');
 libelle text:=nullif(btrim(payload->>'libelle'),'');
 motif text:=nullif(btrim(payload->>'motif'),'');
 motif_req text:=nullif(btrim(payload->>'nom'),'');
 local_site text;
ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
 local_site:=p.site;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object(
   'site',p.site,'admin',true,
   'calendriers',coalesce((select jsonb_agg(to_jsonb(z) order by z.annee desc,z.id desc)
     from edu_org51.calendriers z where z.site=p.site and z.actif),'[]'),
   'jours_ouvres',coalesce((select jsonb_agg(to_jsonb(j) order by j.jour_semaine)
     from edu_org51.jours_ouvres j join edu_org51.calendriers z on z.id=j.calendrier
     where z.site=p.site and z.actif),'[]'),
   'referentiels',coalesce((select jsonb_agg(to_jsonb(z) order by z.liste,z.ordre,z.id)
     from edu_org51.referentiels z where z.site=p.site and not z.archive),'[]'),
   'classes',coalesce((select jsonb_agg(jsonb_build_object(
     'id',h.id,'annee',h.annee,'niveau',h.niveau,'nom',h.nom,'capacite',h.capacite,
     'places',(select count(*) from edu_demo.cycle32 y where y.classe=h.id and y.sortie is null)
   ) order by h.annee desc,h.niveau,h.nom)
   from edu_demo.classes32 h where h.site=p.site),'[]'),
   'journal',(select coalesce(jsonb_agg(to_jsonb(j) order by j.id desc),'[]') from
     (select * from edu_org51.journal51 where site=p.site order by id desc limit 30)j)
  );
 end if;
 if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
 if op='calendrier' then
  if motif_req is null or (payload->>'annee') !~ '^[0-9]{4}/[0-9]{4}$' then raise exception 'Année et nom requis';end if;
  insert into edu_org51.calendriers(site,annee,nom,fuseau,debut,fin,courant)
  values(p.site,payload->>'annee',motif_req,coalesce(nullif(btrim(payload->>'fuseau'),''),'Africa/Casablanca'),
   nullif(payload->>'debut','')::date,nullif(payload->>'fin','')::date,coalesce(payload->>'courant','')='on')
  returning * into c;
  insert into edu_org51.jours_ouvres(calendrier,jour_semaine,ouvert)
  select c.id,g,not(g>5) from generate_series(1,7)g;
  insert into edu_org51.journal51(site,acteur,liste,ref,action,motif) values(p.site,p.id,'calendrier',c.id,'ajouter',motif);
 elsif op='jour_ouvre' then
  select * into c from edu_org51.calendriers where id=ref and site=p.site for update;
  if c.id is null then raise exception 'Calendrier indisponible';end if;
  insert into edu_org51.jours_ouvres(calendrier,jour_semaine,ouvert)
  values(c.id,(payload->>'jour')::int,coalesce(payload->>'ouvert','')='on')
  on conflict(calendrier,jour_semaine) do update set ouvert=excluded.ouvert;
  insert into edu_org51.journal51(site,acteur,liste,ref,action,motif) values(p.site,p.id,'calendrier',c.id,'jour_ouvre',motif);
 elsif nature is not null then
  if op='ajouter' then
   if code is null or libelle is null then raise exception 'Code et libellé requis';end if;
   insert into edu_org51.referentiels(site,liste,code,libelle,ordre,parent_code,capacite,equipements)
   values(p.site,nature,code,libelle,coalesce((payload->>'ordre')::int,0),
    nullif(btrim(payload->>'parent_code'),''),nullif(payload->>'capacite','')::int,
    case when coalesce(payload->>'equipements','')='' then '{}' else string_to_array(payload->>'equipements',',') end)
   returning * into r;
  elsif op in ('renommer','ordonner','archiver','activer') then
   select * into r from edu_org51.referentiels where id=ref and site=p.site and liste=payload->>'liste' for update;
   if r.id is null then raise exception 'Élément introuvable';end if;
   if op='renommer' then
    if libelle is null then raise exception 'Libellé requis';end if;
    update edu_org51.referentiels set libelle=btrim(payload->>'libelle'),updated_at=now() where id=r.id;
   elsif op='ordonner' then
    if (payload->>'ordre') is null then raise exception 'Ordre requis';end if;
    update edu_org51.referentiels set ordre=(payload->>'ordre')::int,updated_at=now() where id=r.id;
   elsif op='archiver' then
    if r.archive then raise exception 'Déjà archivé';end if;
    update edu_org51.referentiels set archive=true,actif=false,updated_at=now() where id=r.id;
   else
    update edu_org51.referentiels set actif=coalesce(payload->>'actif','')='on',updated_at=now() where id=r.id;
   end if;
  else raise exception 'Opération refusée';end if;
  insert into edu_org51.journal51(site,acteur,liste,ref,action,motif) values(p.site,p.id,nature,r.id,op,motif);
 else raise exception 'Opération refusée';end if;
 return edu_interne51.organisation('lire','{}'::jsonb);
end;$$;
revoke all on function edu_interne51.organisation(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne51.organisation(text,jsonb) to authenticated;

create function public.edu_organisation(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne51.organisation(op,payload);$$;
revoke all on function public.edu_organisation(text,jsonb) from public,anon;
grant execute on function public.edu_organisation(text,jsonb) to authenticated;

commit;
