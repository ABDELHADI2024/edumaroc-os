-- V5.3–V5.5 · Planning, moteur de conflits et publication versionnée.
-- Aucun déplacement silencieux : tout conflit bloque la création et est renvoyé avec motif.
begin;
create table edu_org51.seances (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 annee text not null check(annee ~ '^[0-9]{4}/[0-9]{4}$'),
 classe bigint not null references edu_demo.classes32,
 affectation bigint references edu_org51.affectations,
 matiere_code text not null,
 enseignant text not null references edu_demo.profils,
 salle_code text,
 jour_semaine int not null check(jour_semaine between 1 and 7),
 debut time not null, fin time not null,
 semaine text not null default 'T' check(semaine in ('T','A','B')),
 date_debut date, date_fin date,
 type text not null default 'cours' check(type in ('cours','soutien','examen','remplacement','distance')),
 etat text not null default 'brouillon' check(etat in ('brouillon','publie','annule')),
 version int not null default 1,
 motif text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 check(fin>debut), check(date_fin is null or date_debut is null or date_fin>=date_debut)
);
create index seances_site_annee_idx on edu_org51.seances(site,annee,jour_semaine,debut) where etat<>'annule';
create table edu_org51.seance_exceptions (
 id bigint generated always as identity primary key,
 seance bigint not null references edu_org51.seances on delete cascade,
 jour date not null, action text not null check(action in ('deplacer','annuler','remplacer')),
 debut time, fin time, salle_code text, enseignant text references edu_demo.profils,
 motif text not null check(length(motif) between 3 and 300),
 unique(seance,jour)
);
create table edu_org51.publications (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 annee text not null, version int not null,
 acteur text not null references edu_demo.profils,
 motif text, instant timestamptz not null default clock_timestamp()
);
alter table edu_org51.seances enable row level security;
alter table edu_org51.seance_exceptions enable row level security;
alter table edu_org51.publications enable row level security;
revoke all on edu_org51.seances,edu_org51.seance_exceptions,edu_org51.publications from public,anon,authenticated;

create function edu_interne51.conflits53(p_site text,p_annee text,p_classe bigint,p_jour int,
 p_debut time,p_fin time,p_semaine text,p_salle text,p_enseignant text,p_debut_date date,p_fin_date date)
returns text[] language sql stable security definer set search_path='' as $$
 select coalesce(array_agg(x.label),'{}') from (
  select distinct 'Chevauchement '||case when s.enseignant=p_enseignant then 'enseignant'
   when s.salle_code=p_salle and p_salle is not null then 'salle'
   when s.classe=p_classe then 'classe' else 'groupe' end||' · '||s.debut::text||'-'||s.fin::text as label
  from edu_org51.seances s
  where s.site=p_site and s.annee=p_annee and s.etat<>'annule' and s.jour_semaine=p_jour
   and (s.semaine='T' or p_semaine='T' or s.semaine=p_semaine)
   and s.debut<p_fin and s.fin>p_debut
   and (s.enseignant=p_enseignant or (p_salle is not null and s.salle_code=p_salle) or s.classe=p_classe)
   and (p_debut_date is null or s.date_fin is null or s.date_fin>=p_debut_date)
   and (p_fin_date is null or s.date_debut is null or s.date_debut<=p_fin_date)
  union all
  select 'Salle absente du référentiel' where p_salle is not null and not exists(
   select 1 from edu_org51.referentiels r where r.site=p_site and r.liste='salle' and r.code=p_salle and r.actif and not r.archive)
  union all
  select 'Capacité de salle insuffisante' where p_salle is not null and (
   select r.capacite from edu_org51.referentiels r where r.site=p_site and r.liste='salle' and r.code=p_salle) <
   (select h.capacite from edu_demo.classes32 h where h.id=p_classe)
  union all
  select 'Jour fermé' where exists(select 1 from edu_org51.calendriers c
   join edu_org51.jours_ouvres j on j.calendrier=c.id
   where c.site=p_site and c.annee=p_annee and c.courant and j.jour_semaine=p_jour and not j.ouvert)
 )x;
$$;
revoke all on function edu_interne51.conflits53(text,text,bigint,int,time,time,text,text,text,date,date) from public,anon,authenticated;


create function edu_interne51.planning(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; s edu_org51.seances%rowtype;
 refs text[];
 motif text:=nullif(btrim(payload->>'motif'),'');
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='super_admin' then raise exception 'Console plateforme uniquement';end if;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'seances',coalesce((select jsonb_agg(to_jsonb(z) order by z.jour_semaine,z.debut,z.id)
    from edu_org51.seances z where z.site=p.site and z.etat=(case when p.fonction='direction' then z.etat else 'publie' end)
      and (p.fonction='direction' or p.fonction='enseignant' and z.enseignant=p.id or exists(select 1 from edu_demo.parcours41 u
       where edu_demo.enfant_ok(p,u.identite) and (payload->>'enfant' is null or u.identite=(payload->>'enfant')::bigint) and u.classe=z.classe and u.sortie is null
       and (p.fonction='eleve' and u.eleve=p.id or p.fonction='parent' and exists(
        select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
        where l.enfant=u.identite and a.profil=p.id and edu_demo.actif42(l) and 'scolarite'=any(l.droits)))))),'[]'),
   'publications',(select coalesce(jsonb_agg(to_jsonb(q) order by q.id desc),'[]') from
    (select * from edu_org51.publications where site=p.site and p.fonction='direction' order by id desc limit 10)q));
 end if;
 if p.fonction<>'direction' then raise exception 'Accès réservé à la direction';end if;
 if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
 perform 1 from edu_demo.sites where id=p.site for update;
 if op='creer' then
  if not exists(select from edu_org51.affectations a where a.site=p.site and a.id=(payload->>'affectation')::bigint and a.actif and not a.archive and a.classe=(payload->>'classe')::bigint and a.annee=payload->>'annee' and a.enseignant=payload->>'enseignant' and a.matiere_code=payload->>'matiere_code' and (cardinality(a.salles)=0 or payload->>'salle_code'=any(a.salles))) then raise exception 'Affectation incompatible';end if;
  if nullif(payload->>'salle_code','') is not null and not exists(select from edu_org51.referentiels where site=p.site and liste='salle' and code=payload->>'salle_code' and actif and not archive) then raise exception 'Salle indisponible';end if;
  if (payload->>'fin')::time<=(payload->>'debut')::time then raise exception 'Horaires invalides';end if;
  select edu_interne51.conflits53(p.site,payload->>'annee',(payload->>'classe')::bigint,
   (payload->>'jour')::int,(payload->>'debut')::time,(payload->>'fin')::time,coalesce(payload->>'semaine','T'),
   nullif(payload->>'salle_code',''),payload->>'enseignant',
   nullif(payload->>'date_debut','')::date,nullif(payload->>'date_fin','')::date) into refs;
  if cardinality(refs)>0 then return jsonb_build_object('conflits',refs,'cree',false);end if;
  insert into edu_org51.seances(site,annee,classe,affectation,matiere_code,enseignant,salle_code,jour_semaine,debut,fin,semaine,date_debut,date_fin,type,motif)
  values(p.site,payload->>'annee',(payload->>'classe')::bigint,(payload->>'affectation')::bigint,payload->>'matiere_code',
   payload->>'enseignant',nullif(payload->>'salle_code',''),(payload->>'jour')::int,(payload->>'debut')::time,(payload->>'fin')::time,
   coalesce(payload->>'semaine','T'),nullif(payload->>'date_debut','')::date,nullif(payload->>'date_fin','')::date,
   coalesce(payload->>'type','cours'),motif) returning * into s;
 elsif op in ('publier','annuler','exception') then
  select * into s from edu_org51.seances where id=ref and site=p.site for update;
  if s.id is null or s.version is distinct from (payload->>'version')::int then raise exception 'Séance modifiée, actualisez';end if;
  if op='publier' then
   if s.etat<>'brouillon' then raise exception 'Publication impossible';end if;
   update edu_org51.seances set etat='publie',version=version+1,updated_at=now() where id=s.id;
   insert into edu_org51.publications(site,annee,version,acteur,motif)
   values(p.site,s.annee,(select coalesce(max(version),0)+1 from edu_org51.publications where site=p.site and annee=s.annee),p.id,motif);
  elsif op='annuler' then
   if s.etat='annule' then raise exception 'Déjà annulée';end if;
   update edu_org51.seances set etat='annule',version=version+1,updated_at=now() where id=s.id;
  else
   if (payload->>'jour')::date is null then raise exception 'Date requise';end if;
   insert into edu_org51.seance_exceptions(seance,jour,action,debut,fin,salle_code,enseignant,motif)
   values(s.id,(payload->>'jour')::date,coalesce(payload->>'action','annuler'),
    (payload->>'debut')::time,(payload->>'fin')::time,nullif(payload->>'salle_code',''),
    nullif(payload->>'enseignant',''),motif)
   on conflict(seance,jour) do update set action=excluded.action,debut=excluded.debut,fin=excluded.fin,
    salle_code=excluded.salle_code,enseignant=excluded.enseignant,motif=excluded.motif;
  end if;
 else raise exception 'Opération refusée';end if;
 return edu_interne51.planning('lire',payload);
end;$$;
revoke all on function edu_interne51.planning(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne51.planning(text,jsonb) to authenticated;
create function public.edu_planning(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne51.planning(op,payload);$$;
revoke all on function public.edu_planning(text,jsonb) from public,anon;
grant execute on function public.edu_planning(text,jsonb) to authenticated;
commit;
