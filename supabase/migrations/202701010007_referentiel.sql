-- Une identité par matricule et site, plusieurs années par identité.
create table edu_demo.identites41(
 id bigint generated always as identity primary key,site text not null references edu_demo.sites,
 matricule text not null, corrections jsonb not null default '{}', archive boolean not null default false,
 version int not null default 1,unique(site,matricule),unique(site,id));
create table edu_demo.profs41(classe bigint references edu_demo.classes32,profil text references edu_demo.profils,primary key(classe,profil));
create table edu_demo.journal41(
 id bigint generated always as identity primary key,identite bigint not null references edu_demo.identites41,
 auteur text not null references edu_demo.profils,action text not null,motif text,champ text,valeur text,
 demande bigint unique references edu_demo.journal41,instant timestamptz default clock_timestamp());
create index on edu_demo.journal41(identite,id);
alter table edu_demo.identites41 enable row level security;
alter table edu_demo.profs41 enable row level security;
alter table edu_demo.journal41 enable row level security;
revoke all on edu_demo.identites41,edu_demo.profs41,edu_demo.journal41 from public,anon,authenticated;
insert into edu_demo.identites41(site,matricule)
select distinct d.site,c.matricule from edu_demo.candidatures d join edu_demo.cycle32 c on c.dossier=d.id where d.etat='inscrit' and c.matricule is not null order by 1,2;
create function edu_demo.ouvrir41() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.matricule is not null and new.confirmation is not null and old.confirmation is null then
  insert into edu_demo.identites41(site,matricule) select site,new.matricule from edu_demo.candidatures where id=new.dossier and etat='inscrit'
  on conflict(site,matricule) do update set archive=false,version=edu_demo.identites41.version+1;
 end if;
 return new;
end;$$;
revoke all on function edu_demo.ouvrir41() from public,anon,authenticated;
create trigger inscription41 after update of confirmation on edu_demo.cycle32 for each row execute function edu_demo.ouvrir41();
create view edu_demo.parcours41 as
select i.id as identite,d.site,d.parent,v.eleve,d.id as dossier,d.annee,d.enfant,d.naissance,d.fiche,d.niveau,d.famille,d.pieces,
 v.classe,h.nom as groupe,v.fermeture,v.sortie,v.frais,v.verse,v.confirmation
from edu_demo.identites41 i join edu_demo.cycle32 v on v.matricule=i.matricule
join edu_demo.candidatures d on d.id=v.dossier and d.site=i.site left join edu_demo.classes32 h on h.id=v.classe
where d.etat='inscrit';
revoke all on edu_demo.parcours41 from public,anon,authenticated;
create index on edu_demo.cycle32(matricule);

create function public.edu_referentiel(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;i edu_demo.identites41%rowtype;q edu_demo.journal41%rowtype;
 admin boolean;bureau boolean;champ text:=payload->>'champ';val text:=nullif(btrim(payload->>'valeur'),'');
 motif text:=nullif(btrim(payload->>'motif'),'');ref bigint; cl bigint; prof text; cible edu_demo.classes32%rowtype;
 an edu_demo.parcours41%rowtype;resultat jsonb;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 admin:=p.fonction='direction';
 bureau:=admin or exists(select 1 from edu_demo.sites where id=p.site and secretaire=p.id);
 if op='prof' and admin then
  cl:=(payload->>'classe')::bigint;prof:=payload->>'prof';
  if not exists(select 1 from edu_demo.classes32 where id=cl and site=p.site) or not exists(select 1 from edu_demo.profils where id=prof and site=p.site and fonction='enseignant') then raise exception 'Classe ou enseignant indisponible';end if;
  if payload->>'actif'='oui' then insert into edu_demo.profs41 values(cl,prof) on conflict do nothing;
  else delete from edu_demo.profs41 where classe=cl and profil=prof;end if;
  insert into edu_demo.evenements33(site,acteur,action,details) values(p.site,p.id,'prof',jsonb_build_object('classe',cl,'prof',prof,'actif',payload->>'actif'));
 elsif op is distinct from 'lire' then
  perform pg_advisory_xact_lock(327001);
  select * into i from edu_demo.identites41 where site=p.site and id=(payload->>'id')::bigint for update;
  if i.id is null or not (bureau or (p.fonction in ('parent','eleve') and exists(select 1 from edu_demo.parcours41 u where u.identite=i.id and (u.parent=p.id or u.eleve=p.id) and u.sortie is null))) then raise exception 'Fiche indisponible';end if;
  if i.version is distinct from (payload->>'version')::int then raise exception 'La fiche a changé. Actualisez.';end if;
  if motif is null or length(motif)>500 then raise exception 'Précisez le motif';end if;
  if i.archive and op<>'restaurer' then raise exception 'Fiche archivée';end if;
  if op in ('archiver','restaurer') and admin then
   update edu_demo.identites41 set archive=(op='archiver') where id=i.id;
  elsif op='affecter' and admin then
   select * into an from edu_demo.parcours41 where identite=i.id and dossier=(payload->>'dossier')::bigint and sortie is null;
   select * into cible from edu_demo.classes32 where id=(payload->>'classe')::bigint and site=p.site and annee=an.annee;
   if cible.id is null or cible.id=an.classe then raise exception 'Choisissez une autre classe de la même année';end if;
   if cible.niveau<>an.niveau then
    if exists(select 1 from edu_demo.cycle32 where dossier=an.dossier and accord is not null) then raise exception 'Retirez le contrat signé avant de changer le niveau';end if;
    update edu_demo.candidatures set niveau=cible.niveau,fiche=fiche||jsonb_build_object('niveau',cible.niveau),version=version+1 where id=an.dossier;
   end if;
   perform edu_demo.moteur32('placer',jsonb_build_object('id',an.dossier,'version',(select version from edu_demo.candidatures where id=an.dossier),'classe',cible.id));
   if not exists(select 1 from edu_demo.cycle32 where dossier=an.dossier and classe=cible.id) then raise exception 'Aucune place disponible';end if;
   champ:='classe';val:=an.annee||' · '||coalesce(an.groupe,'Sans classe')||' → '||cible.nom;
  elsif op in ('demander','modifier','accepter','refuser') then
   if op<>'demander' and not bureau then raise exception 'Traitement réservé au secrétariat';end if;
   if op in ('accepter','refuser') then
    select * into q from edu_demo.journal41 where identite=i.id and id=(payload->>'demande')::bigint and action='demander';
    if q.id is null or exists(select 1 from edu_demo.journal41 where demande=q.id) then raise exception 'Demande déjà traitée ou indisponible';end if;
    ref:=q.id;champ:=q.champ;val:=q.valeur;
   end if;
   if champ is null or (champ not in ('enfant','naissance','lieu','nationalite','adresse','tel','email','urgence') and champ !~ '^extra[0-9]{1,2}$') or val is null or length(val)>180 then raise exception 'Champ ou valeur non valide';end if;
   if champ='naissance' and (val::date>current_date or val::date<date '1900-01-01') then raise exception 'Naissance non valide';end if;
   if champ='tel' and val !~ '^[+0-9 ()-]{8,22}$' then raise exception 'Téléphone non valide';end if;
   if champ='email' and val !~ '^[^ @]+@[^ @]+[.][^ @]+$' then raise exception 'E-mail non valide';end if;
   if op='demander' and (bureau or champ in ('tel','email','adresse','urgence') and p.fonction='eleve' or champ like 'extra%') then raise exception 'Champ indisponible';end if;
   if op in ('modifier','accepter') then
    update edu_demo.identites41 set corrections=corrections||jsonb_build_object(champ,val) where id=i.id;
   end if;
  else raise exception 'Action indisponible';end if;
  update edu_demo.identites41 set version=version+1 where id=i.id;
  insert into edu_demo.journal41(identite,auteur,action,motif,champ,valeur,demande) values(i.id,p.id,op,motif,champ,val,ref);
 end if;
 with visibles as (
  select u.* from edu_demo.parcours41 u where u.site=p.site and (bureau or u.parent=p.id or u.eleve=p.id or
   (u.sortie is null and exists(select 1 from edu_demo.profs41 t where t.classe=u.classe and t.profil=p.id)))
 ), derniere as (select distinct on (identite) * from visibles order by identite,annee desc,dossier desc)
 select coalesce(jsonb_agg(jsonb_build_object('id',i1.id,'version',i1.version,'matricule',i1.matricule,'archive',i1.archive,
 'fiche',case when bureau or u.parent=p.id then u.fiche||jsonb_build_object('enfant',u.enfant,'naissance',u.naissance)||i1.corrections
 else jsonb_build_object('enfant',coalesce(i1.corrections->>'enfant',u.enfant))||case when u.eleve=p.id then jsonb_build_object('naissance',coalesce(i1.corrections->>'naissance',u.naissance::text),'lieu',coalesce(i1.corrections->>'lieu',u.fiche->>'lieu'),'nationalite',coalesce(i1.corrections->>'nationalite',u.fiche->>'nationalite')) else '{}'::jsonb end end,
 'champs',case when bureau or u.parent=p.id then (select champs from edu_demo.candidatures where id=u.dossier) end,
 'annees',(select jsonb_agg(jsonb_build_object('annee',z.annee,'niveau',z.niveau,'classe',z.groupe,'dossier',z.dossier,'sortie',z.sortie,'fermeture',z.fermeture,'date',z.confirmation)
 ||case when bureau or z.parent=p.id then jsonb_build_object('frais',z.frais,'verse',z.verse,'pieces',z.pieces,'docs',(select jsonb_object_agg(split_part(o.name,'/',2),o.name order by o.created_at) from storage.objects o where o.bucket_id='edu-inscriptions' and o.name like z.dossier||'/%')) else '{}'::jsonb end order by z.annee desc,z.dossier desc) from visibles z where z.identite=i1.id),
 'journal',(select coalesce(jsonb_agg(jsonb_build_object('id',j.id,'date',j.instant,'action',j.action,'champ',j.champ,'valeur',j.valeur,'motif',j.motif,'acteur',case when bureau then j.auteur end,'demande',j.demande) order by j.id desc),'[]') from edu_demo.journal41 j where j.identite=i1.id and (bureau or j.auteur=p.id or exists(select 1 from edu_demo.journal41 j0 where j0.id=j.demande and j0.auteur=p.id))))
 order by u.enfant,i1.id),'[]') into resultat from derniere u join edu_demo.identites41 i1 on i1.id=u.identite where bureau or not i1.archive;
 return jsonb_build_object('bureau',bureau,'admin',admin,'rows',resultat,'charte',(select charte from edu_demo.sites where id=p.site),
 'classes',case when admin then (select coalesce(jsonb_agg(jsonb_build_object('id',h.id,'annee',h.annee,'niveau',h.niveau,'nom',h.nom,'profs',(select coalesce(jsonb_agg(t.profil),'[]') from edu_demo.profs41 t where t.classe=h.id)) order by h.nom),'[]') from edu_demo.classes32 h where h.site=p.site) end,
 'profs',case when admin then (select coalesce(jsonb_agg(id),'[]') from edu_demo.profils where site=p.site and fonction='enseignant') end);
end;$$;
revoke all on function public.edu_referentiel(text,jsonb) from public,anon;
grant execute on function public.edu_referentiel(text,jsonb) to authenticated;
