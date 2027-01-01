-- V6 · Cours, cahier de textes, devoirs, remises et corrections.
-- Idempotence des remises, séparation stricte des copies, corrigés non publiés invisibles.
begin;
create schema if not exists edu_cours6;
revoke all on schema edu_cours6 from public,anon,authenticated;
grant usage on schema edu_cours6 to authenticated;

create table edu_cours6.journal (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, seance bigint not null references edu_org51.seances,
 auteur text not null references edu_demo.profils, realise text, objectifs text, ressources text,
 travail text, seance_suivante text,
 etat text not null default 'brouillon' check(etat in ('brouillon','publie','annule')),
 version int not null default 1, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 unique(seance)
);

create table edu_cours6.bibliotheque (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, matiere_code text not null,
 niveau text, classe bigint references edu_demo.classes32,
 titre text not null check(length(titre) between 1 and 180),
 type text not null check(type in ('texte','fichier','lien')),
 contenu text, cle_storage text, url text, corrige boolean not null default false,
 diffuse boolean not null default false, version int not null default 1,
 archive boolean not null default false, created_at timestamptz not null default now(),
 check(type<>'lien' or url ~ '^https://')
);

create table edu_cours6.devoirs (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, classe bigint not null references edu_demo.classes32,
 matiere_code text not null, auteur text not null references edu_demo.profils,
 consigne text not null check(length(consigne) between 3 and 4000),
 ouverture timestamptz not null default now(), echeance timestamptz not null,
 tolerance_min int not null default 0 check(tolerance_min between 0 and 1440),
 bareme numeric(6,2) check(bareme is null or bareme>0),
 tentatives int not null default 1 check(tentatives between 1 and 10),
 retard_accepte boolean not null default false, hors_ligne boolean not null default false,
 etat text not null default 'brouillon' check(etat in ('brouillon','publie','annule')),
 version int not null default 1, created_at timestamptz not null default now(),
 check(echeance>ouverture)
);
create index devoirs_classe_idx on edu_cours6.devoirs(site,classe,etat,echeance);

create table edu_cours6.remises (
 id bigint generated always as identity primary key,
 devoir bigint not null references edu_cours6.devoirs,
 identite bigint not null references edu_demo.identites41,
 auteur text not null references edu_demo.profils,
 texte text, cle_storage text, tentative int not null default 1 check(tentative between 1 and 10),
 etat text not null default 'rendu' check(etat in ('rendu','retire','annule')),
 cle_idempotence text not null,
 horodatage timestamptz not null default clock_timestamp(),
 unique(devoir,identite,cle_idempotence)
);
create index remises_devoir_idx on edu_cours6.remises(devoir,identite,horodatage desc);

create table edu_cours6.corrections (
 remise bigint primary key references edu_cours6.remises,
 auteur text not null references edu_demo.profils,
 commentaire_prive text, commentaire_public text,
 note numeric(6,2), publie boolean not null default false,
 updated_at timestamptz not null default now()
);

alter table edu_cours6.journal enable row level security;
alter table edu_cours6.bibliotheque enable row level security;
alter table edu_cours6.devoirs enable row level security;
alter table edu_cours6.remises enable row level security;
alter table edu_cours6.corrections enable row level security;
revoke all on edu_cours6.journal,edu_cours6.bibliotheque,edu_cours6.devoirs,edu_cours6.remises,edu_cours6.corrections from public,anon,authenticated;

create schema if not exists edu_interne6;
revoke all on schema edu_interne6 from public,anon,authenticated;
grant usage on schema edu_interne6 to authenticated;

create function edu_interne6.cours(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; d edu_cours6.devoirs%rowtype; r edu_cours6.remises%rowtype;
 cl edu_demo.classes32%rowtype;
 ident bigint:=(payload->>'enfant')::bigint;
 cle text:=nullif(btrim(payload->>'cle'),'');
 motif text:=nullif(btrim(payload->>'motif'),'');
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='super_admin' then raise exception 'Console plateforme uniquement';end if;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'devoirs',coalesce((select jsonb_agg(to_jsonb(z) order by z.echeance) from edu_cours6.devoirs z where z.site=p.site and
   (p.fonction='direction' or edu_demo.matiere_ok(p,z.classe,z.matiere_code) or z.etat='publie' and z.ouverture<=now() and exists(select from edu_demo.parcours41 u where u.classe=z.classe and edu_demo.enfant_ok(p,u.identite) and u.sortie is null and (ident is null or u.identite=ident)))),'[]'),
   'remises',coalesce((select jsonb_agg(to_jsonb(x)||case when y.publie or edu_demo.matiere_ok(p,z.classe,z.matiere_code) then jsonb_build_object('commentaire_public',y.commentaire_public,'note',y.note) else '{}'::jsonb end)
   from edu_cours6.remises x join edu_cours6.devoirs z on z.id=x.devoir left join edu_cours6.corrections y on y.remise=x.id
   where z.site=p.site and (edu_demo.matiere_ok(p,z.classe,z.matiere_code) or edu_demo.enfant_ok(p,x.identite) and (ident is null or x.identite=ident))),'[]'));
 end if;
 if op='creer_devoir' then
  if not edu_demo.matiere_ok(p,(payload->>'classe')::bigint,payload->>'matiere_code') then raise exception 'Affectation requise';end if;
  if p.fonction not in ('enseignant','direction') then raise exception 'Réservé aux enseignants';end if;
  if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
  select * into cl from edu_demo.classes32 where id=(payload->>'classe')::bigint and site=p.site;
  if cl.id is null then raise exception 'Classe indisponible';end if;
  insert into edu_cours6.devoirs(site,classe,matiere_code,auteur,consigne,ouverture,echeance,tolerance_min,bareme,tentatives,retard_accepte,hors_ligne)
  values(p.site,cl.id,payload->>'matiere_code',p.id,motif,coalesce(nullif(payload->>'ouverture','')::timestamptz,now()),
   (payload->>'echeance')::timestamptz,coalesce((payload->>'tolerance')::int,0),nullif(payload->>'bareme','')::numeric,
   coalesce((payload->>'tentatives')::int,1),coalesce(payload->>'retard','')='on',coalesce(payload->>'hors_ligne','')='on')
  returning * into d;
 elsif op='publier_devoir' then
  if p.fonction not in ('enseignant','direction') then raise exception 'Réservé aux enseignants';end if;
  if motif is null then raise exception 'Motif obligatoire';end if;
  select * into d from edu_cours6.devoirs where id=ref and site=p.site for update;
  if d.id is null or not edu_demo.matiere_ok(p,d.classe,d.matiere_code) or d.etat<>'brouillon' or d.version is distinct from (payload->>'version')::int then raise exception 'Devoir modifié, actualisez';end if;
  update edu_cours6.devoirs set etat='publie',version=version+1 where id=d.id;
 elsif op='remettre' then
  if p.fonction<>'eleve' then raise exception 'Seul l’élève peut remettre';end if;
  if cle is null or length(cle)<8 then raise exception 'Clé de remise requise';end if;
  select * into d from edu_cours6.devoirs where id=ref and site=p.site and etat='publie' for update;
  if d.id is null or not edu_demo.enfant_ok(p,ident) or now()<d.ouverture or (not d.retard_accepte and now()>d.echeance+d.tolerance_min*interval '1 minute') then raise exception 'Devoir indisponible ou échéance dépassée';end if;
  if not exists(select 1 from edu_demo.parcours41 u where u.identite=ident and u.classe=d.classe and u.eleve=p.id and u.sortie is null) then raise exception 'Classe incompatible';end if;
  select * into r from edu_cours6.remises where devoir=d.id and identite=ident and cle_idempotence=cle;
  if r.id is not null then return jsonb_build_object('deja',true,'remise',r.id);end if;
  if (select count(*) from edu_cours6.remises where devoir=d.id and identite=ident and etat='rendu')>=d.tentatives then raise exception 'Nombre de tentatives atteint';end if;
  insert into edu_cours6.remises(devoir,identite,auteur,texte,cle_storage,tentative,cle_idempotence)
  values(d.id,ident,p.id,nullif(btrim(payload->>'texte'),''),nullif(payload->>'cle_storage',''),
   (select count(*)+1 from edu_cours6.remises where devoir=d.id and identite=ident),cle) returning * into r;
 elsif op='corriger' then
  if p.fonction not in ('enseignant','direction') then raise exception 'Réservé aux enseignants';end if;
  if motif is null or length(motif)>3000 then raise exception 'Commentaire requis';end if;
  select * into r from edu_cours6.remises where id=ref for update;
  if r.id is null or not exists(select from edu_cours6.devoirs z where z.id=r.devoir and z.site=p.site and edu_demo.matiere_ok(p,z.classe,z.matiere_code)) then raise exception 'Remise introuvable';end if;
  insert into edu_cours6.corrections(remise,auteur,commentaire_prive,commentaire_public,note,publie)
  values(r.id,p.id,motif,nullif(payload->>'public',''),nullif(payload->>'note','')::numeric,coalesce(payload->>'diffuser','')='on')
  on conflict(remise) do update set commentaire_prive=excluded.commentaire_prive,
   commentaire_public=excluded.commentaire_public,note=excluded.note,publie=excluded.publie,updated_at=now();
 else raise exception 'Opération refusée';end if;
 return edu_interne6.cours('lire',jsonb_build_object('enfant',ident));
end;$$;
revoke all on function edu_interne6.cours(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne6.cours(text,jsonb) to authenticated;
create function public.edu_cours(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne6.cours(op,payload);$$;
revoke all on function public.edu_cours(text,jsonb) from public,anon;
grant execute on function public.edu_cours(text,jsonb) to authenticated;
commit;
