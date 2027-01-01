-- V11 · Personnel et ressources humaines.
-- Séparation personne / contrat / permissions applicatives ; remplacement borné et révocable.
begin;
create schema if not exists edu_rh11;
revoke all on schema edu_rh11 from public,anon,authenticated;
grant usage on schema edu_rh11 to authenticated;

create table edu_rh11.personnes (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 matricule_interne text not null,
 nom text not null check(length(nom) between 2 and 120),
 email text,
 profil text unique references edu_demo.profils,
 archive boolean not null default false,
 created_at timestamptz not null default now(),
 unique(site,matricule_interne)
);

create table edu_rh11.contrats (
 id bigint generated always as identity primary key,
 personne bigint not null references edu_rh11.personnes,
 site text not null references edu_demo.sites,
 fonction text not null check(fonction in ('enseignant','surveillance','secretariat','direction','employe')),
 debut date not null, fin date,
 volume_horaire int not null check(volume_horaire between 1 and 60),
 etat text not null default 'actif' check(etat in ('actif','suspendu','termine')),
 unique(personne,site,debut),
 check(fin is null or fin>=debut)
);

create table edu_rh11.affectations (
 contrat bigint not null references edu_rh11.contrats,
 site text not null references edu_demo.sites,
 classe bigint references edu_demo.classes32,
 matiere_code text,
 debut date not null, fin date,
 primary key(contrat,site,classe,matiere_code,debut)
);

create table edu_rh11.conges (
 id bigint generated always as identity primary key,
 contrat bigint not null references edu_rh11.contrats,
 debut date not null, fin date not null,
 motif text not null check(length(motif) between 3 and 300),
 etat text not null default 'demande' check(etat in ('demande','accorde','refuse','annule')),
 decide_par text references edu_demo.profils,
 check(fin>=debut)
);

create table edu_rh11.remplacements (
 id bigint generated always as identity primary key,
 conge bigint not null references edu_rh11.conges,
 remplacement bigint not null references edu_rh11.personnes,
 debut date not null, fin date not null,
 perimetre_classes bigint[] not null default '{}',
 revoque_le timestamptz,
 acteur text not null references edu_demo.profils,
 check(fin>=debut)
);

alter table edu_rh11.personnes enable row level security;
alter table edu_rh11.contrats enable row level security;
alter table edu_rh11.affectations enable row level security;
alter table edu_rh11.conges enable row level security;
alter table edu_rh11.remplacements enable row level security;
revoke all on edu_rh11.personnes,edu_rh11.contrats,edu_rh11.affectations,edu_rh11.conges,edu_rh11.remplacements from public,anon,authenticated;

create schema if not exists edu_interne11;
revoke all on schema edu_interne11 from public,anon,authenticated;
grant usage on schema edu_interne11 to authenticated;

create function edu_interne11.rh(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; per edu_rh11.personnes%rowtype;
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='super_admin' then raise exception 'Console plateforme uniquement';end if;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'personnes',case when p.fonction='direction' then
     coalesce((select jsonb_agg(to_jsonb(z) order by z.nom) from edu_rh11.personnes z where z.site=p.site and not z.archive),'[]')
    else coalesce((select jsonb_agg(to_jsonb(z)) from edu_rh11.personnes z where z.profil=p.id),'[]') end,
   'contrats',coalesce((select jsonb_agg(to_jsonb(c)||jsonb_build_object(
     'effectif',c.etat='actif' and (c.fin is null or c.fin>=timezone('Africa/Casablanca',now())::date)))
    from edu_rh11.contrats c join edu_rh11.personnes z on z.id=c.personne
    where c.site=p.site and (p.fonction='direction' or z.profil=p.id)),'[]'),
   'conges',coalesce((select jsonb_agg(to_jsonb(z)) from edu_rh11.conges z
    join edu_rh11.contrats c on c.id=z.contrat join edu_rh11.personnes x on x.id=c.personne
    where c.site=p.site and (p.fonction='direction' or x.profil=p.id)),'[]'),
   'remplacements',case when p.fonction='direction' then
     coalesce((select jsonb_agg(to_jsonb(z)) from edu_rh11.remplacements z
      join edu_rh11.conges g on g.id=z.conge join edu_rh11.contrats c on c.id=g.contrat
      where c.site=p.site),'[]') else '[]' end);
 end if;
 if p.fonction<>'direction' then raise exception 'Gestion RH réservée à la direction';end if;
 if op='creer_personne' then
  if payload->>'nom' is null or payload->>'matricule_interne' is null then raise exception 'Nom et identifiant interne requis';end if;
  if nullif(payload->>'profil','') is not null and not exists(select from edu_demo.profils where site=p.site and id=payload->>'profil' and fonction not in ('parent','eleve','super_admin')) then raise exception 'Profil hors périmètre';end if;
  insert into edu_rh11.personnes(site,matricule_interne,nom,email,profil)
  values(p.site,payload->>'matricule_interne',payload->>'nom',nullif(payload->>'email',''),nullif(payload->>'profil',''))
  returning * into per;
 elsif op='creer_contrat' then
  if not exists(select from edu_rh11.personnes where site=p.site and id=ref and not archive) then raise exception 'Personnel hors site';end if;
  insert into edu_rh11.contrats(personne,site,fonction,debut,fin,volume_horaire)
  values(ref,p.site,payload->>'fonction',(payload->>'debut')::date,nullif(payload->>'fin','')::date,(payload->>'volume_horaire')::int);
 elsif op='suspendre_contrat' then
  update edu_rh11.contrats set etat='suspendu' where id=ref and site=p.site;
  if not found then raise exception 'Contrat introuvable';end if;
 elsif op='decider_conge' then
  if payload->>'etat' not in ('accorde','refuse') then raise exception 'Décision invalide';end if;
  update edu_rh11.conges set etat=payload->>'etat',decide_par=p.id
  where id=ref and exists(select 1 from edu_rh11.contrats c where c.id=contrat and c.site=p.site);
  if not found then raise exception 'Congé introuvable';end if;
 elsif op='remplacer' then
  if not exists(select from edu_rh11.conges g join edu_rh11.contrats c on g.contrat=c.id where g.id=ref and c.site=p.site)
   or not exists(select from edu_rh11.personnes where id=(payload->>'remplacement')::bigint and site=p.site and not archive)
   or exists(select from unnest(string_to_array(payload->>'classes',',')) v where not exists(select from edu_demo.classes32 where id=v::bigint and site=p.site)) then raise exception 'Remplacement hors périmètre';end if;
  insert into edu_rh11.remplacements(conge,remplacement,debut,fin,perimetre_classes,acteur)
  values(ref,(payload->>'remplacement')::bigint,(payload->>'debut')::date,(payload->>'fin')::date,
   coalesce(array(select x::bigint from unnest(string_to_array(coalesce(payload->>'classes',''),','))x),'{}'::bigint[]),p.id);
 elsif op='revoquer_remplacement' then
  update edu_rh11.remplacements set revoque_le=now()
  where id=ref and revoque_le is null and exists(select 1 from edu_rh11.conges g
   join edu_rh11.contrats c on c.id=g.contrat where g.id=conge and c.site=p.site);
  if not found then raise exception 'Remplacement introuvable';end if;
 else raise exception 'Opération refusée';end if;
 return edu_interne11.rh('lire',payload);
end;$$;
revoke all on function edu_interne11.rh(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne11.rh(text,jsonb) to authenticated;
create function public.edu_rh(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne11.rh(op,payload);$$;
revoke all on function public.edu_rh(text,jsonb) from public,anon;
grant execute on function public.edu_rh(text,jsonb) to authenticated;
commit;
