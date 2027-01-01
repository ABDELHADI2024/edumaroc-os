-- V7 · Évaluations, notes, moyennes, examens et bulletins.
-- Calcul serveur exact en décimal, zéro distinct de Non noté/Absent/Dispensé/En attente.
begin;
create schema if not exists edu_notes7;
revoke all on schema edu_notes7 from public,anon,authenticated;
grant usage on schema edu_notes7 to authenticated;

create table edu_notes7.regles (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, annee text not null,
 niveau text, filiere text,
 bareme_defaut numeric(6,2) not null default 20 check(bareme_defaut>0),
 coeff_defaut numeric(5,2) not null default 1 check(coeff_defaut>=0),
 arrondi int not null default 2 check(arrondi between 0 and 3),
 date_effet date not null default current_date,
 actif boolean not null default true
);
create unique index regles_unique_idx on edu_notes7.regles(site,annee,coalesce(niveau,''),coalesce(filiere,''),date_effet);

create table edu_notes7.evaluations (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 classe bigint not null references edu_demo.classes32,
 matiere_code text not null, periode text not null,
 type text not null default 'controle' check(type in ('controle','examen','rattrapage','oral','pratique')),
 bareme numeric(6,2) not null check(bareme>0),
 coefficient numeric(5,2) not null check(coefficient>=0),
 date date not null default current_date,
 auteur text not null references edu_demo.profils,
 etat text not null default 'brouillon' check(etat in ('brouillon','valide','verrouille')),
 version int not null default 1,
 publie boolean not null default false,
 created_at timestamptz not null default now()
);
create index evaluations_classe_idx on edu_notes7.evaluations(site,classe,periode,publie);

create table edu_notes7.notes (
 evaluation bigint not null references edu_notes7.evaluations,
 identite bigint not null references edu_demo.identites41,
 statut text not null default 'non_note' check(statut in ('note','non_note','absent','dispense','attente')),
 valeur numeric(6,2),
 commentaire text,
 auteur text not null references edu_demo.profils,
 updated_at timestamptz not null default now(),
 primary key(evaluation,identite),
 check((statut='note' and valeur is not null and valeur>=0) or (statut<>'note' and valeur is null))
);

create table edu_notes7.bulletins (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, annee text not null, periode text not null,
 identite bigint not null references edu_demo.identites41,
 moyenne numeric(6,2), appreciation text,
 etat text not null default 'brouillon' check(etat in ('brouillon','publie')),
 version int not null default 1, publie_par text references edu_demo.profils, publie_le timestamptz,
 unique(site,annee,periode,identite,version)
);

alter table edu_notes7.regles enable row level security;
alter table edu_notes7.evaluations enable row level security;
alter table edu_notes7.notes enable row level security;
alter table edu_notes7.bulletins enable row level security;
revoke all on edu_notes7.regles,edu_notes7.evaluations,edu_notes7.notes,edu_notes7.bulletins from public,anon,authenticated;

-- Normalisation vers /20 et moyenne pondérée : seules les notes 'note' entrent dans le calcul.
-- Exemple : 8/10 coeff 1 et 12/20 coeff 2 => (16*1 + 12*2)/3 = 13,33/20.
create function edu_notes7.moyenne_identite(p_identite bigint,p_periode text) returns numeric
language sql stable security definer set search_path='' as $$
 select case when sum(e.coefficient)>0 then
  round(sum((n.valeur*20/e.bareme)*e.coefficient)/sum(e.coefficient),2)
  else null end
 from edu_notes7.notes n join edu_notes7.evaluations e on e.id=n.evaluation
 where n.identite=p_identite and e.periode=p_periode and e.publie and n.statut='note';
$$;
revoke all on function edu_notes7.moyenne_identite(bigint,text) from public,anon,authenticated;
grant execute on function edu_notes7.moyenne_identite(bigint,text) to authenticated;

create schema if not exists edu_interne7;
revoke all on schema edu_interne7 from public,anon,authenticated;
grant usage on schema edu_interne7 to authenticated;

create function edu_interne7.notes(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; e edu_notes7.evaluations%rowtype;
 ident bigint:=(payload->>'enfant')::bigint;
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'evaluations',coalesce((select jsonb_agg(to_jsonb(z) order by z.date desc,z.id)
    from edu_notes7.evaluations z where z.site=p.site
     and (p.fonction in ('direction','enseignant') or z.publie)),'[]'),
   'notes',case when p.fonction in ('direction','enseignant') then
     coalesce((select jsonb_agg(to_jsonb(z)||jsonb_build_object('normalise20',round(z.valeur*20/e2.bareme,2))
      from edu_notes7.notes z join edu_notes7.evaluations e2 on e2.id=z.evaluation
      where e2.site=p.site),'[]')
    else coalesce((select jsonb_agg(to_jsonb(z)||jsonb_build_object('normalise20',round(z.valeur*20/e2.bareme,2))
      from edu_notes7.notes z join edu_notes7.evaluations e2 on e2.id=z.evaluation
      where e2.site=p.site and e2.publie and z.identite=ident
       and (p.fonction='eleve' and exists(select 1 from edu_demo.parcours41 u where u.identite=ident and u.eleve=p.id and u.sortie is null)
        or p.fonction='parent' and exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
         where l.enfant=ident and a.profil=p.id and edu_demo.actif42(l) and 'scolarite'=any(l.droits)))),'[]') end,
   'moyenne',case when ident is not null then edu_notes7.moyenne_identite(ident,payload->>'periode') else null end,
   'bulletins',coalesce((select jsonb_agg(to_jsonb(b) order by b.id desc)
    from edu_notes7.bulletins b where b.site=p.site
     and (p.fonction in ('direction','enseignant') and b.etat='brouillon'
      or b.etat='publie' and (p.fonction in ('direction','enseignant')
       or exists(select 1 from edu_demo.parcours41 u where u.identite=b.identite and u.sortie is null
        and (p.fonction='eleve' and u.eleve=p.id or p.fonction='parent' and exists(
         select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
         where l.enfant=b.identite and a.profil=p.id and edu_demo.actif42(l) and 'scolarite'=any(l.droits)))))),'[]'));
 end if;
 if p.fonction='direction' and op='creer_evaluation' then
  insert into edu_notes7.evaluations(site,classe,matiere_code,periode,type,bareme,coefficient,date,auteur)
  values(p.site,(payload->>'classe')::bigint,payload->>'matiere_code',payload->>'periode',
   coalesce(payload->>'type','controle'),(payload->>'bareme')::numeric,(payload->>'coefficient')::numeric,
   coalesce(nullif(payload->>'date','')::date,current_date),p.id) returning * into e;
  return edu_interne7.notes('lire',payload);
 end if;
 if op='saisir' then
  if p.fonction not in ('enseignant','direction') then raise exception 'Réservé à l’enseignant';end if;
  select * into e from edu_notes7.evaluations where id=ref and site=p.site for update;
  if e.id is null or e.etat='verrouille' then raise exception 'Évaluation indisponible ou verrouillée';end if;
  if (payload->>'statut')='note' and (payload->>'valeur')::numeric is not null
   and (payload->>'valeur')::numeric>e.bareme then raise exception 'Valeur supérieure au barème';end if;
  insert into edu_notes7.notes(evaluation,identite,statut,valeur,commentaire,auteur)
  values(e.id,ident,coalesce(payload->>'statut','non_note'),nullif(payload->>'valeur','')::numeric,
   nullif(payload->>'commentaire',''),p.id)
  on conflict(evaluation,identite) do update set statut=excluded.statut,valeur=excluded.valeur,
   commentaire=excluded.commentaire,auteur=excluded.auteur,updated_at=now();
  return edu_interne7.notes('lire',payload);
 end if;
 if op in ('valider','publier_evaluation','verrouiller') and p.fonction in ('enseignant','direction') then
  select * into e from edu_notes7.evaluations where id=ref and site=p.site for update;
  if e.id is null or e.version is distinct from (payload->>'version')::int then raise exception 'Évaluation modifiée, actualisez';end if;
  if op='publier_evaluation' and p.fonction<>'direction' then raise exception 'Publication par la direction';end if;
  if op='valider' and e.etat<>'brouillon' then raise exception 'Déjà validée';end if;
  update edu_notes7.evaluations set
   etat=case when op='valider' then 'valide' when op='verrouiller' then 'verrouille' else e.etat end,
   publie=(op='publier_evaluation'),version=version+1 where id=e.id;
  return edu_interne7.notes('lire',payload);
 end if;
 if op='publier_bulletin' and p.fonction='direction' then
  insert into edu_notes7.bulletins(site,annee,periode,identite,moyenne,appreciation,etat,version,publie_par,publie_le)
  values(p.site,payload->>'annee',payload->>'periode',ident,
   edu_notes7.moyenne_identite(ident,payload->>'periode'),nullif(payload->>'appreciation',''),'publie',1,p.id,now())
  on conflict(site,annee,periode,identite,version) do nothing;
  return edu_interne7.notes('lire',payload);
 end if;
 raise exception 'Opération refusée';
end;$$;
revoke all on function edu_interne7.notes(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne7.notes(text,jsonb) to authenticated;
create function public.edu_notes(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne7.notes(op,payload);$$;
revoke all on function public.edu_notes(text,jsonb) from public,anon;
grant execute on function public.edu_notes(text,jsonb) to authenticated;
commit;
