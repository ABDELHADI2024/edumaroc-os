-- V10 · Quatre sous-modules activables indépendamment : transport, cantine, garderie, activités.
-- Aucune inscription automatique à une prestation payante ; capacité atomique et liste d'attente.
begin;
create schema if not exists edu_serv10;
revoke all on schema edu_serv10 from public,anon,authenticated;
grant usage on schema edu_serv10 to authenticated;

create table edu_serv10.parametres (
 site text not null references edu_demo.sites,
 module text not null check(module in ('transport','cantine','garderie','activites')),
 actif boolean not null default false,
 primary key(site,module)
);

create table edu_serv10.offres (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 module text not null check(module in ('transport','cantine','garderie','activites')),
 code text not null, libelle text not null check(length(libelle) between 2 and 120),
 capacite int not null check(capacite between 1 and 1000),
 tarif_cents bigint not null default 0 check(tarif_cents>=0),
 actif boolean not null default true,
 unique(site,module,code)
);

create table edu_serv10.inscriptions (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 module text not null check(module in ('transport','cantine','garderie','activites')),
 offre bigint not null references edu_serv10.offres,
 identite bigint not null references edu_demo.identites41,
 etat text not null check(etat in ('inscrit','attente','annule','suspendu')),
 debut date, fin date,
 cle_idempotence text not null,
 cree_par text not null references edu_demo.profils,
 cree_le timestamptz not null default clock_timestamp(),
 unique(site,module,identite,cle_idempotence)
);
create unique index inscription_ouverte on edu_serv10.inscriptions(offre,identite) where etat in ('inscrit','attente');
create index inscriptions_offre_idx on edu_serv10.inscriptions(offre,etat);

create table edu_serv10.presences (
 id bigint generated always as identity primary key,
 inscription bigint not null references edu_serv10.inscriptions,
 jour date not null,
 type text not null check(type in ('montee','descente','repas','arrivee','depart','seance')),
 acteur text not null references edu_demo.profils,
 autorisation_verifiee boolean not null default false,
 motif text,
 instant timestamptz not null default clock_timestamp(),
 unique(inscription,jour,type)
);

alter table edu_serv10.parametres enable row level security;
alter table edu_serv10.offres enable row level security;
alter table edu_serv10.inscriptions enable row level security;
alter table edu_serv10.presences enable row level security;
revoke all on edu_serv10.parametres,edu_serv10.offres,edu_serv10.inscriptions,edu_serv10.presences from public,anon,authenticated;

create schema if not exists edu_interne10;
revoke all on schema edu_interne10 from public,anon,authenticated;
grant usage on schema edu_interne10 to authenticated;

create function edu_interne10.services(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; o edu_serv10.offres%rowtype; i edu_serv10.inscriptions%rowtype;
 categorie text:=payload->>'module';
 ident bigint:=(payload->>'enfant')::bigint;
 cle text:=nullif(btrim(payload->>'cle'),'');
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='super_admin' then raise exception 'Console plateforme uniquement';end if;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'parametres',coalesce((select jsonb_agg(to_jsonb(z)) from edu_serv10.parametres z where z.site=p.site),'[]'),
   'offres',coalesce((select jsonb_agg(to_jsonb(z)) from edu_serv10.offres z
    where z.site=p.site and z.actif and exists(select 1 from edu_serv10.parametres q
     where q.site=z.site and q.module=z.module and q.actif)),'[]'),
   'inscriptions',coalesce((select jsonb_agg(to_jsonb(z) order by z.cree_le desc) from edu_serv10.inscriptions z
    where z.site=p.site and (p.fonction in ('direction','secretariat','enseignant','surveillance')
     or exists(select 1 from edu_demo.parcours41 u where u.identite=z.identite and u.sortie is null
      and (p.fonction='eleve' and u.eleve=p.id
       or p.fonction='parent' and exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
        where l.enfant=z.identite and a.profil=p.id and edu_demo.actif42(l) and ('gestion'=any(l.droits) or 'sortie'=any(l.droits))))))),'[]'));
 end if;
 if p.fonction='direction' and op='activer_module' then
  if categorie is null then raise exception 'Module requis';end if;
  insert into edu_serv10.parametres(site,module,actif) values(p.site,categorie,coalesce(payload->>'actif','')='on')
  on conflict(site,module) do update set actif=excluded.actif;
  return edu_interne10.services('lire',payload);
 end if;
 if op='creer_offre' and p.fonction='direction' then
  insert into edu_serv10.offres(site,module,code,libelle,capacite,tarif_cents) values(p.site,categorie,payload->>'code',payload->>'libelle',(payload->>'capacite')::int,coalesce((payload->>'tarif_cents')::bigint,0));
  return edu_interne10.services('lire','{}');
 end if;
 if op='inscrire' then
  if p.fonction not in ('direction','parent') or not edu_demo.enfant_ok(p,ident,'gestion') then raise exception 'Mandat requis';end if;
  if cle is null or length(cle)<8 then raise exception 'Clé d’inscription requise';end if;
  if not exists(select 1 from edu_serv10.parametres q where q.site=p.site and q.module=categorie and q.actif) then
   raise exception 'Service non activé pour ce site';end if;
  if p.fonction='parent' then
   if (payload->>'autorise') is distinct from 'on' then raise exception 'Aucune inscription automatique à une prestation payante';end if;
   if not exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
    where l.enfant=ident and a.profil=p.id and edu_demo.actif42(l) and 'gestion'=any(l.droits)) then
    raise exception 'Mandat de gestion requis';end if;
  elsif p.fonction='eleve' then
   if not exists(select 1 from edu_demo.parcours41 u where u.identite=ident and u.eleve=p.id and u.sortie is null) then
    raise exception 'Identité incompatible';end if;
  elsif p.fonction<>'direction' then raise exception 'Inscription refusée';end if;
  select * into o from edu_serv10.offres where id=ref and site=p.site and module=categorie and actif for update;
  if o.id is null then raise exception 'Offre indisponible';end if;
  select * into i from edu_serv10.inscriptions where offre=o.id and identite=ident and etat in ('inscrit','attente');
  if i.id is not null then return edu_interne10.services('lire','{}')||jsonb_build_object('deja',true,'inscription',i.id,'etat',i.etat);end if;
  insert into edu_serv10.inscriptions(site,module,offre,identite,etat,debut,fin,cle_idempotence,cree_par)
  values(p.site,categorie,o.id,ident,
   case when (select count(*) from edu_serv10.inscriptions where offre=o.id and etat='inscrit')<o.capacite then 'inscrit' else 'attente' end,
   nullif(payload->>'debut','')::date,nullif(payload->>'fin','')::date,cle,p.id) returning * into i;
  return edu_interne10.services('lire','{}')||jsonb_build_object('inscription',i.id,'etat',i.etat);
 end if;
 if op='annuler' then
  select * into i from edu_serv10.inscriptions where id=ref and site=p.site for update;
  if i.id is null or i.etat='annule' then raise exception 'Inscription indisponible';end if;
  if p.fonction='parent' and not exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
   where l.enfant=i.identite and a.profil=p.id and edu_demo.actif42(l) and 'gestion'=any(l.droits)) then
   raise exception 'Mandat requis';end if;
  if p.fonction not in ('direction','parent') then raise exception 'Annulation refusée';end if;
  update edu_serv10.inscriptions set etat='annule' where id=i.id;
  return edu_interne10.services('lire',payload);
 end if;
 if op='pointer' then
  if p.fonction not in ('direction','secretariat','enseignant','surveillance') then raise exception 'Pointage réservé au personnel';end if;
  select * into i from edu_serv10.inscriptions where id=ref and site=p.site and etat='inscrit' for update;
  if i.id is null or not exists(select from edu_serv10.parametres q where q.site=p.site and q.module=i.module and q.actif) then raise exception 'Inscription inactive';end if;
  if i.module='garderie' and payload->>'type'='depart' then
   if not exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
    where l.enfant=i.identite and l.id=(payload->>'lien')::bigint and payload->>'autorise'='on' and edu_demo.actif42(l) and 'sortie'=any(l.droits)) then
    raise exception 'Remise refusée : autorisation de sortie non vérifiée';end if;
  end if;
  insert into edu_serv10.presences(inscription,jour,type,acteur,autorisation_verifiee,motif)
  values(i.id,(payload->>'jour')::date,payload->>'type',p.id,coalesce(payload->>'autorise','')='on',nullif(payload->>'motif',''))
  on conflict(inscription,jour,type) do nothing;
  return edu_interne10.services('lire',payload);
 end if;
 raise exception 'Opération refusée';
end;$$;
revoke all on function edu_interne10.services(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne10.services(text,jsonb) to authenticated;
create function public.edu_services(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne10.services(op,payload);$$;
revoke all on function public.edu_services(text,jsonb) from public,anon;
grant execute on function public.edu_services(text,jsonb) to authenticated;
commit;
