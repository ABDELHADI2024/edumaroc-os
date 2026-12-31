-- V2.1 • dépend du schéma privé edu_demo de demo.sql
create table edu_demo.eleves (
 site text references edu_demo.sites not null, numero int not null, nom text not null, classe text not null,
 primary key(site, numero));
insert into edu_demo.eleves values
('agdal',1,'Lina Amrani','2AC A'),('agdal',2,'Yasmine Filali','2AC A'),('agdal',3,'Mehdi Saïd','2AC A'),
('sale',1,'Adam Amrani','6e B'),('sale',2,'Amal Karim','6e B'),('sale',3,'Ali Amine','6e B');
create table edu_demo.liens (
 profil text references edu_demo.profils primary key,site text not null,numero int not null,
 foreign key(site,numero) references edu_demo.eleves);
insert into edu_demo.liens select id,site,1 from edu_demo.profils where fonction in ('parent','eleve');
create table edu_demo.appels (
 id bigint generated always as identity primary key,site text references edu_demo.sites not null,
 jour date not null,heure int not null check(heure in (8,10,11,14,15)),auteur text references edu_demo.profils not null,
 unique(site,jour,heure), unique(site,id));
create table edu_demo.presences (
 id bigint generated always as identity primary key,site text not null,appel bigint not null,numero int not null,
 minutes int not null check(minutes between 0 and 60),etat text not null check(etat in ('present','controle','attente','depose','complement','refuse','accepte','annule')),
 version int not null default 1,publie boolean not null default false,justification text,reponse text,
 foreign key(site,numero) references edu_demo.eleves, foreign key(site,appel) references edu_demo.appels(site,id), unique(appel,numero));
create table edu_demo.journal (
 presence bigint not null references edu_demo.presences, version int not null, profil text not null references edu_demo.profils,
 etat text not null, commentaire text, ajoute timestamptz not null default now(), primary key(presence,version));
alter table edu_demo.eleves enable row level security;
alter table edu_demo.liens enable row level security;
alter table edu_demo.appels enable row level security;
alter table edu_demo.presences enable row level security;
alter table edu_demo.journal enable row level security;
create index on edu_demo.presences(site,numero);
revoke all on all tables in schema edu_demo from public,anon,authenticated;
create function public.edu_assiduite(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; z edu_demo.presences%rowtype;
 a bigint; el int; n int; j date; h int; m int; t text; msg text:=btrim(coalesce(payload->>'texte','')); et text;
begin
 select * into p from edu_demo.profils where auth_id=auth.uid();
 if p.id is null then raise exception 'Profil non affecté'; end if;
 select numero into el from edu_demo.liens where profil=p.id and site=p.site;
 if length(msg)>700 then raise exception 'Message trop long'; end if;
 if op='appel' and p.fonction='enseignant' then
  j:=(payload->>'jour')::date;h:=(payload->>'heure')::int;
  if j is null or j not between date '2026-09-01' and date '2027-07-31' or extract(isodow from j)>5 or h is null or h not in (8,10,11,14,15) then raise exception 'Séance non valide'; end if;
  insert into edu_demo.appels(site,jour,heure,auteur) values(p.site,j,h,p.id) on conflict do nothing returning id into a;
  if a is null then raise exception 'Appel déjà transmis'; end if;
  for n in select numero from edu_demo.eleves where site=p.site loop
   m:=(payload->'lignes'->>n::text)::int;
   if m is null or m not between 0 and 60 then raise exception 'Appel incomplet'; end if;
   insert into edu_demo.presences(site,appel,numero,minutes,etat) values(p.site,a,n,m,case when m=0 then 'present' else 'controle' end) returning * into z;
   insert into edu_demo.journal values(z.id,1,p.id,z.etat,null,now());
  end loop;
 elsif op in ('confirmer','annuler','justifier','accepter','refuser','completer') then
  if not ((p.fonction='parent' and op='justifier') or (p.fonction='surveillance' and op<>'justifier')) then raise exception 'Action non autorisée'; end if;
  select * into z from edu_demo.presences where id=(payload->>'id')::bigint and site=p.site and (p.fonction='surveillance' or (numero=el and publie)) for update;
  if z.id is null then raise exception 'Dossier indisponible'; end if;
  if z.version is distinct from (payload->>'version')::int then raise exception 'Version modifiée. Actualisez.'; end if;
  et:=case
   when op='confirmer' and z.etat='controle' then 'attente'
   when op='annuler' and z.etat not in ('present','annule') then 'annule'
   when op='justifier' and z.etat in ('attente','depose','refuse','complement') then 'depose'
   when op='accepter' and z.etat='depose' then 'accepte'
   when op='refuser' and z.etat='depose' then 'refuse'
   when op='completer' and z.etat='depose' then 'complement' end;
  if et is null then raise exception 'Transition indisponible'; end if;
  if op in ('justifier','annuler','refuser','completer') and msg='' then raise exception 'Motif obligatoire'; end if;
  update edu_demo.presences set etat=et,version=version+1,publie=publie or op='confirmer',
   justification=case when op='justifier' then msg else justification end,
   reponse=case when op='justifier' then null else nullif(msg,'') end where id=z.id returning * into z;
  insert into edu_demo.journal values(z.id,z.version,p.id,et,nullif(msg,''),now());
 elsif op is distinct from 'lire' then raise exception 'Action non autorisée';
 end if;
 return jsonb_build_object('role',p.fonction,'site',p.site,'nom',(select nom from edu_demo.sites where id=p.site),
 'eleves',(select coalesce(jsonb_agg(jsonb_build_object('numero',s.numero,'nom',s.nom,'classe',s.classe) order by s.numero),'[]') from edu_demo.eleves s where s.site=p.site and (p.fonction in ('direction','surveillance','enseignant') or s.numero=el)),
 'lignes',(select coalesce(jsonb_agg(jsonb_build_object('id',r.id,'numero',r.numero,'jour',c.jour,'heure',c.heure,'minutes',r.minutes,'etat',r.etat,'version',r.version)
 || case when p.fonction in ('parent','surveillance') then jsonb_build_object('texte',r.justification,'reponse',r.reponse) else '{}'::jsonb end
 order by c.jour desc,c.heure desc,r.numero),'[]') from edu_demo.presences r join edu_demo.appels c on c.id=r.appel
 where r.site=p.site and (p.fonction='enseignant' and c.auteur=p.id or p.fonction='surveillance' and r.minutes>0 or p.fonction='direction' and r.publie and r.etat<>'annule' or p.fonction in ('parent','eleve') and r.numero=el and r.publie)));
end;$$;
revoke all on function public.edu_assiduite(text,jsonb) from public,anon,authenticated;
grant execute on function public.edu_assiduite(text,jsonb) to authenticated;
