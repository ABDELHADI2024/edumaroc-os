create table edu_demo.classes32(
 id bigint generated always as identity primary key,site text not null references edu_demo.sites,
 annee text not null check(annee ~ '^[0-9]{4}/[0-9]{4}$' and right(annee,4)::int=left(annee,4)::int+1),
 niveau text not null check(length(niveau) between 1 and 40),nom text not null check(length(nom) between 1 and 60),
 capacite int not null check(capacite between 1 and 500),unique(site,annee,niveau,nom));
create table edu_demo.cycle32(
 dossier bigint primary key references edu_demo.candidatures,
 classe bigint references edu_demo.classes32, attente timestamptz, souhait bigint references edu_demo.classes32,
 matricule text,eleve text references edu_demo.profils,
 frais numeric(10,2) not null default 0, minimum numeric(10,2) not null default 0,
 verse numeric(10,2) not null default 0,conditions text not null default '',
 check(verse between 0 and frais and minimum between 0 and frais),
 entree bigint references edu_demo.candidatures,sortie timestamptz,confirmation timestamptz);
create index on edu_demo.cycle32(classe) where sortie is null;
create table edu_demo.paiements32(dossier bigint references edu_demo.cycle32,reference text not null,
 montant numeric(10,2) not null check(montant>0),acteur text references edu_demo.profils,jour timestamptz default now(),primary key(dossier,reference));
create table edu_demo.acces32(code uuid primary key default gen_random_uuid(),dossier bigint references edu_demo.cycle32 not null,
 fonction text not null check(fonction in ('parent','eleve')),email text not null,expiration timestamptz default now()+interval '72 hours', unique(dossier,fonction));
create table edu_demo.transfert32(code uuid primary key default gen_random_uuid(),dossier bigint unique references edu_demo.cycle32 not null,
 destination text not null references edu_demo.sites,expiration timestamptz default now()+interval '72 hours',cible bigint unique references edu_demo.candidatures);
alter table edu_demo.classes32 enable row level security;
alter table edu_demo.cycle32 enable row level security;
alter table edu_demo.paiements32 enable row level security;
alter table edu_demo.acces32 enable row level security;
alter table edu_demo.transfert32 enable row level security;
revoke all on edu_demo.classes32,edu_demo.cycle32,edu_demo.paiements32,edu_demo.acces32,edu_demo.transfert32 from public,anon,authenticated;
create function edu_demo.init32() returns trigger language plpgsql set search_path='' as $$
begin
 insert into edu_demo.cycle32(dossier,matricule,eleve)
 values(new.id,(select matricule from edu_demo.cycle32 where dossier=new.origine),(select eleve from edu_demo.cycle32 where dossier=new.origine));
 return new;
end;$$;
create trigger init32 after insert on edu_demo.candidatures for each row execute function edu_demo.init32();
insert into edu_demo.cycle32(dossier,matricule,confirmation)
 select id,case when etat='inscrit' then upper(site)||'-'||id end,case when etat='inscrit' then modifie end from edu_demo.candidatures;
update edu_demo.cycle32 c set matricule=p.matricule from edu_demo.candidatures d join edu_demo.cycle32 p on p.dossier=d.origine where c.dossier=d.id;
alter function public.edu_inscription(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.edu_inscription(text,jsonb) from public,anon,authenticated;

create function public.edu_activation(invitation uuid) returns boolean language plpgsql security definer set search_path='' as $$
declare a edu_demo.acces32%rowtype; d edu_demo.candidatures%rowtype; ident text; mail text;
begin
 select lower(email) into mail from auth.users where id=auth.uid() and email_confirmed_at is not null;
 select * into a from edu_demo.acces32 where code=invitation and email=mail and expiration>now() for update;
 if a.code is null then raise exception 'Vérifiez le compte confirmé et le code';end if;
 select * into strict d from edu_demo.candidatures where id=a.dossier for update;
 if d.etat<>'inscrit' or exists(select 1 from edu_demo.cycle32 where dossier=d.id and sortie is not null) then raise exception 'Inscription inactive';end if;
 select id into ident from edu_demo.profils where auth_id=auth.uid() and site=d.site and fonction=a.fonction;
 if ident is null then
  ident:=gen_random_uuid()::text;
  insert into edu_demo.profils(id,email,fonction,site,auth_id) values(ident,mail,a.fonction,d.site,auth.uid());
 end if;
 if a.fonction='parent' and d.parent is null then
  update edu_demo.candidatures set parent=ident where id=d.id;
 elsif a.fonction='eleve' and not exists(select 1 from edu_demo.cycle32 where eleve=ident or (dossier=d.id and eleve is not null)) then
  update edu_demo.cycle32 set eleve=ident where dossier=d.id;
 else raise exception 'Compte déjà associé';end if;
 delete from edu_demo.acces32 where code=a.code;
 return true;
end;$$;
revoke all on function public.edu_activation(uuid) from public,anon;
grant execute on function public.edu_activation(uuid) to authenticated;

create function public.edu_inscription(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;d edu_demo.candidatures%rowtype;c edu_demo.cycle32%rowtype;
 r jsonb; action text:=op; k bigint:=nullif(payload->>'classe','')::bigint; choix bigint; cle uuid; t edu_demo.transfert32%rowtype;
 dest text:=btrim(payload->>'destination'); cible_id bigint; m numeric(10,2); lib text; a text;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='eleve' then
  if op<>'lire' then raise exception 'Lecture uniquement';end if;
  return jsonb_build_object('eleve',true,'rows',coalesce((select jsonb_agg(jsonb_build_object('id',u.id,'enfant',u.enfant,'annee',u.annee,'niveau',u.niveau,'matricule',v.matricule,'classe',h.nom,'sortie',v.sortie))
    from edu_demo.cycle32 v join edu_demo.candidatures u on u.id=v.dossier left join edu_demo.classes32 h on h.id=v.classe
    where v.eleve=p.id and u.site=p.site and u.etat='inscrit'),'[]'::jsonb));
 end if;
 if op in ('classe','tarif','versement','inscrit','placer','acces','depart','arrivee','retirer') then
  if p.fonction<>'direction' then raise exception 'Direction requise';end if;
  action:='lire';
  perform pg_advisory_xact_lock(327001);
  if op='classe' then
   insert into edu_demo.classes32(site,annee,niveau,nom,capacite) values(p.site,payload->>'annee',btrim(payload->>'niveau'),btrim(payload->>'nom'),(payload->>'capacite')::int)
   on conflict(site,annee,niveau,nom) do update set capacite=excluded.capacite returning id into choix;
   if (select count(*) from edu_demo.cycle32 where classe=choix and sortie is null)>(payload->>'capacite')::int then raise exception 'Des élèves occupent ces places';end if;
  elsif op='arrivee' then
   select * into t from edu_demo.transfert32 where code=(payload->>'code')::uuid and destination=p.site and cible is null and expiration>now() for update;
   if t.code is null then raise exception 'Transfert indisponible';end if;
   select * into strict d from edu_demo.candidatures where id=t.dossier;
   cible_id:=edu_demo.creer(p.site,null,(select jsonb_object_agg(key,value) from jsonb_each(d.fiche) where key in ('enfant','naissance','niveau','massar','tel','pere','mere','tuteur')),'envoye');
   update edu_demo.candidatures set annee=d.annee where id=cible_id;
   update edu_demo.cycle32 set entree=d.id where dossier=cible_id;
   update edu_demo.transfert32 set cible=cible_id where code=t.code;
  else
   select * into d from edu_demo.candidatures where id=(payload->>'id')::bigint and site=p.site for update;
   if d.id is null or d.version is distinct from (payload->>'version')::int then raise exception 'Actualisez le dossier';end if;
   select * into strict c from edu_demo.cycle32 where dossier=d.id for update;
   if c.sortie is not null then raise exception 'Transfert terminé';end if;
   if op='tarif' and d.etat in ('admis','verifie') then
    update edu_demo.cycle32 set frais=(payload->>'frais')::numeric,minimum=(payload->>'minimum')::numeric,conditions=left(coalesce(payload->>'conditions',''),800) where dossier=d.id;
   elsif op='versement' and d.etat in ('admis','inscrit') then
    m:=(payload->>'montant')::numeric;lib:=nullif(btrim(payload->>'reference'),'');
    if m<=0 or m+c.verse>c.frais or lib is null then raise exception 'Vérifiez le montant et la référence';end if;
    insert into edu_demo.paiements32 values(d.id,lib,m,p.id,now());
    update edu_demo.cycle32 set verse=verse+m where dossier=d.id;
   elsif op in ('placer','inscrit') and ((op='inscrit' and d.etat='admis') or (op='placer' and d.etat='inscrit')) then
    if c.verse<c.minimum then raise exception 'Minimum de paiement non atteint';end if;
    if k is not null and not exists(select 1 from edu_demo.classes32 h where h.id=k and h.site=d.site and h.annee=d.annee and h.niveau=d.niveau) then raise exception 'Classe incompatible';end if;
    select h.id into choix from edu_demo.classes32 h where h.site=d.site and h.annee=d.annee and h.niveau=d.niveau and (k is null or h.id=k)
     and (select count(*) from edu_demo.cycle32 v where v.classe=h.id and v.sortie is null and v.dossier<>d.id)<h.capacite
     and not exists(select 1 from edu_demo.cycle32 v join edu_demo.candidatures u on u.id=v.dossier where u.site=d.site and u.annee=d.annee and u.niveau=d.niveau and v.attente<coalesce(c.attente,now()) and (v.souhait is null or v.souhait=h.id) and v.verse>=v.minimum)
     order by (select count(*) from edu_demo.cycle32 v where v.classe=h.id and v.sortie is null),h.id limit 1;
    if choix is null then
     if c.classe is not null then raise exception 'Classe complète, affectation actuelle conservée';end if;
     update edu_demo.cycle32 set attente=coalesce(attente,now()),souhait=k where dossier=d.id;
    else
     if op='inscrit' then
      perform edu_demo.edu_inscription('inscrit',payload);
      if c.entree is not null then
       update edu_demo.cycle32 set sortie=now() where dossier=c.entree and sortie is null;
       if not found then raise exception 'Transfert inactif';end if;
      end if;
     end if;
     update edu_demo.cycle32 set attente=null,souhait=null,classe=choix,matricule=coalesce(matricule,upper(d.site)||'-'||d.id),confirmation=coalesce(confirmation,now()) where dossier=d.id;
    end if;
   elsif op='retirer' and c.attente is not null then
    update edu_demo.cycle32 set attente=null,souhait=null where dossier=d.id;
   elsif op='acces' and d.etat='inscrit' then
    a:=payload->>'fonction';
    if (a='parent' and d.parent is not null) or (a='eleve' and c.eleve is not null) or coalesce(payload->>'email','') !~ '^[^ @]+@[^ @]+[.][^ @]+$' then raise exception 'Vérifiez le compte et son adresse';end if;
    insert into edu_demo.acces32(dossier,fonction,email) values(d.id,a,lower(btrim(payload->>'email'))) on conflict(dossier,fonction) do update set code=gen_random_uuid(),email=excluded.email,expiration=excluded.expiration returning code into cle;
   elsif op='depart' and d.etat='inscrit' then
    if dest=p.site or not exists(select 1 from edu_demo.sites where id=dest) then raise exception 'Destination invalide';end if;
    if exists(select 1 from edu_demo.transfert32 z join edu_demo.candidatures u on u.id=z.cible where z.dossier=d.id and u.etat<>'refuse') then raise exception 'Transfert déjà en cours';end if;
    insert into edu_demo.transfert32(dossier,destination) values(d.id,dest) on conflict(dossier) do update set destination=excluded.destination,code=gen_random_uuid(),cible=null,expiration=excluded.expiration returning code into cle;
   else raise exception 'Étape indisponible';end if;
  end if;
 elsif op='renouveler' and exists(select 1 from edu_demo.cycle32 where dossier=(payload->>'id')::bigint and sortie is not null) then raise exception 'Dossier transféré';
 end if;
 r:=edu_demo.edu_inscription(action,case when action='lire' then '{}'::jsonb else payload end);
 return r||jsonb_build_object('cle',cle,'classes',case when p.fonction='direction' then (select coalesce(jsonb_agg(to_jsonb(h)||jsonb_build_object('effectif',(select count(*) from edu_demo.cycle32 v where v.classe=h.id and v.sortie is null)) order by h.nom),'[]') from edu_demo.classes32 h where h.site=p.site) end,
 'rows',coalesce((select jsonb_agg(z.item||jsonb_build_object('cycle', (to_jsonb(v)-'entree'-'eleve')||jsonb_build_object('nom',h.nom,'actif',v.eleve is not null,'paiements',(select jsonb_agg(to_jsonb(q)-'acteur' order by q.jour) from edu_demo.paiements32 q where q.dossier=v.dossier))) order by z.ord)
 from jsonb_array_elements(r->'rows') with ordinality z(item,ord) join edu_demo.cycle32 v on v.dossier=(z.item->>'id')::bigint left join edu_demo.classes32 h on h.id=v.classe),'[]'));
exception when unique_violation then raise exception 'Référence ou dossier déjà enregistré';
end;$$;
revoke all on function public.edu_inscription(text,jsonb) from public,anon;
grant execute on function public.edu_inscription(text,jsonb) to authenticated;
insert into edu_demo.classes32(site,annee,niveau,nom,capacite) values('agdal','2027/2028','6e','6e A',24),('sale','2027/2028','6e','6e B',24);
