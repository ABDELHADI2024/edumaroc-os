-- V5.2 · Affectations année + site + niveau + classe/groupe + matière + enseignant + volume.
-- Contrôle de cohérence référentiel, site et enseignant côté serveur.
begin;
create table edu_org51.affectations (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 annee text not null check(annee ~ '^[0-9]{4}/[0-9]{4}$' and right(annee,4)::int=left(annee,4)::int+1),
 niveau text not null check(length(niveau) between 1 and 40),
 classe bigint not null references edu_demo.classes32,
 groupe_code text,
 matiere_code text not null,
 enseignant text not null references edu_demo.profils,
 volume_horaire int not null check(volume_horaire between 1 and 40),
 duree_minutes int not null default 60 check(duree_minutes between 15 and 240),
 salles text[] not null default '{}',
 contraintes text not null default '',
 version int not null default 1,
 actif boolean not null default true,
 archive boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(site,annee,classe,matiere_code,enseignant,groupe_code)
);
create index affectations_site_annee_idx on edu_org51.affectations(site,annee,classe) where not archive;
alter table edu_org51.affectations enable row level security;
revoke all on edu_org51.affectations from public,anon,authenticated;

create function edu_interne51.affectations(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; a edu_org51.affectations%rowtype; c edu_demo.classes32%rowtype;
 motif text:=nullif(btrim(payload->>'motif'),'');
 ref bigint:=(payload->>'ref')::bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'admin',true,
   'affectations',coalesce((select jsonb_agg(to_jsonb(z) order by z.annee desc,z.classe,z.matiere_code,z.id)
    from edu_org51.affectations z where z.site=p.site and not z.archive),'[]'),
   'referentiels',coalesce((select jsonb_agg(to_jsonb(z) order by z.liste,z.ordre,z.id)
    from edu_org51.referentiels z where z.site=p.site and not z.archive and z.actif),'[]'),
   'classes',coalesce((select jsonb_agg(jsonb_build_object('id',h.id,'annee',h.annee,'niveau',h.niveau,'nom',h.nom,'capacite',h.capacite,
    'places',(select count(*) from edu_demo.cycle32 y where y.classe=h.id and y.sortie is null)) order by h.annee desc,h.nom)
    from edu_demo.classes32 h where h.site=p.site),'[]'),
   'enseignants',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'email',q.email) order by q.email)
    from edu_demo.profils q where q.site=p.site and q.fonction='enseignant'),'[]'));
 end if;
 if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
 if op='ajouter' then
  select * into c from edu_demo.classes32 where id=(payload->>'classe')::bigint and site=p.site;
  if c.id is null or c.annee is distinct from payload->>'annee' or c.niveau is distinct from payload->>'niveau' then
   raise exception 'Classe, année ou niveau incompatible';end if;
  if not exists(select 1 from edu_demo.profils q where id=payload->>'enseignant' and site=p.site and fonction='enseignant') then
   raise exception 'Enseignant du site requis';end if;
  if not exists(select 1 from edu_org51.referentiels z where z.site=p.site and z.liste='matiere' and z.code=payload->>'matiere_code' and z.actif and not z.archive) then
   raise exception 'Matière non référencée';end if;
  if nullif(payload->>'groupe_code','') is not null and not exists(
   select 1 from edu_org51.referentiels z where z.site=p.site and z.liste='groupe' and z.code=payload->>'groupe_code' and z.actif and not z.archive) then
   raise exception 'Groupe non référencé';end if;
  if coalesce(payload->>'salles','')<>'' then
   if exists(select 1 from unnest(string_to_array(payload->>'salles',','))s
    where not exists(select 1 from edu_org51.referentiels z where z.site=p.site and z.liste='salle' and z.code=s and z.actif and not z.archive)) then
    raise exception 'Salle non référencée';end if;
  end if;
  if (payload->>'volume_horaire')::int not between 1 and 40 or (payload->>'duree_minutes')::int not between 15 and 240 then
   raise exception 'Volume ou durée invalide';end if;
  insert into edu_org51.affectations(site,annee,niveau,classe,groupe_code,matiere_code,enseignant,volume_horaire,duree_minutes,salles,contraintes)
  values(p.site,payload->>'annee',payload->>'niveau',c.id,nullif(payload->>'groupe_code',''),payload->>'matiere_code',
   payload->>'enseignant',(payload->>'volume_horaire')::int,(payload->>'duree_minutes')::int,
   case when coalesce(payload->>'salles','')='' then '{}' else string_to_array(payload->>'salles',',') end,
   coalesce(left(payload->>'contraintes',300),'')) returning * into a;
 elsif op in ('modifier','archiver') then
  select * into a from edu_org51.affectations where id=ref and site=p.site for update;
  if a.id is null or a.version is distinct from (payload->>'version')::int then raise exception 'Affectation modifiée, actualisez';end if;
  if op='archiver' then
   if a.archive then raise exception 'Déjà archivée';end if;
   update edu_org51.affectations set archive=true,actif=false,version=version+1,updated_at=now() where id=a.id;
  else
   if (payload->>'volume_horaire')::int not between 1 and 40 or (payload->>'duree_minutes')::int not between 15 and 240 then
    raise exception 'Volume ou durée invalide';end if;
   update edu_org51.affectations set volume_horaire=(payload->>'volume_horaire')::int,
    duree_minutes=(payload->>'duree_minutes')::int,contraintes=coalesce(left(payload->>'contraintes',300),''),
    version=version+1,updated_at=now() where id=a.id;
  end if;
 else raise exception 'Opération refusée';end if;
 insert into edu_org51.journal51(site,acteur,liste,ref,action,motif) values(p.site,p.id,'affectation',a.id,op,motif);
 return edu_interne51.affectations('lire','{}'::jsonb);
end;$$;
revoke all on function edu_interne51.affectations(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne51.affectations(text,jsonb) to authenticated;

create function public.edu_affectations(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne51.affectations(op,payload);$$;
revoke all on function public.edu_affectations(text,jsonb) from public,anon;
grant execute on function public.edu_affectations(text,jsonb) to authenticated;

create function edu_demo.matiere_ok(p edu_demo.profils,cl bigint,mat text) returns boolean language sql stable set search_path='' as $$
 select exists(select from edu_org51.affectations a where a.site=p.site and a.classe=cl and a.matiere_code=mat and a.actif and not a.archive and (p.fonction='direction' or (p.fonction='enseignant' and a.enseignant=p.id)));
$$;
create function edu_demo.enfant_ok(p edu_demo.profils,i bigint,droit text default 'scolarite') returns boolean language sql stable set search_path='' as $$
 select exists(select from edu_demo.fiches47 f where f.id=i and f.site=p.site and not f.archive and f.sortie is null and
 (p.fonction='direction' or (p.fonction='eleve' and f.eleve=p.id and droit='scolarite') or (p.fonction='parent' and exists(
 select from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte where l.site=p.site and l.enfant=i and a.profil=p.id and edu_demo.actif42(l) and droit=any(l.droits)))));
$$;
revoke all on function edu_demo.matiere_ok(edu_demo.profils,bigint,text),edu_demo.enfant_ok(edu_demo.profils,bigint,text) from public,anon,authenticated;
commit;
