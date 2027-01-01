-- V4.2 · Les identités des adultes sont locales. Seul le compte authentifié réunit ses propres mandats.
create table edu_demo.adultes42(
 id bigint generated always as identity primary key,site text not null references edu_demo.sites,
 nom text not null check(length(nom) between 2 and 100),tel text check(tel ~ '^[+0-9 ()-]{8,22}$'),
 email text,profil text references edu_demo.profils,unique(site,id),unique(site,profil));
create table edu_demo.liens42(
 id bigint generated always as identity primary key,site text not null,
 enfant bigint not null,adulte bigint not null,relation text not null check(length(relation) between 2 and 55),
 droits text[] not null default '{}',urgence int check(urgence between 1 and 9),
 debut date,fin date,suspendu boolean not null default false,
 foreign key(site,enfant) references edu_demo.identites41(site,id),
 foreign key(site,adulte) references edu_demo.adultes42(site,id),
 unique(enfant,adulte),check(fin is null or debut is null or fin>=debut),
 check(droits <@ array['legal','finance','scolarite','documents','sortie','gestion']));
create table edu_demo.foyers42(enfant bigint primary key references edu_demo.identites41, situation text not null default 'Non précisée',
 consigne text not null default '',blocage boolean default false not null,version int default 1 not null);
create table edu_demo.invitations42(code uuid primary key default gen_random_uuid(),lien bigint unique not null references edu_demo.liens42,
 expire timestamptz not null default now()+interval '72 hours');
create table edu_demo.actions42(id bigint generated always as identity primary key,enfant bigint not null references edu_demo.identites41,
 lien bigint references edu_demo.liens42,acteur text not null references edu_demo.profils,
 action text not null,motif text not null,instant timestamptz not null default clock_timestamp(),detail jsonb not null);
create index on edu_demo.actions42(enfant,id);
create index on edu_demo.liens42(adulte);
alter table edu_demo.adultes42 enable row level security;
alter table edu_demo.liens42 enable row level security;
alter table edu_demo.foyers42 enable row level security;
alter table edu_demo.invitations42 enable row level security;
alter table edu_demo.actions42 enable row level security;
revoke all on edu_demo.adultes42,edu_demo.liens42,edu_demo.foyers42,edu_demo.invitations42,edu_demo.actions42 from public,anon,authenticated;

-- Rattachement initial des titulaires historiques, sans déduire une autorité légale de leur intitulé.
create function edu_demo.initial42() returns trigger language plpgsql security definer set search_path='' as $$
declare d edu_demo.candidatures%rowtype;mat text;ident bigint;personne bigint;
begin
 if tg_table_name='cycle32' then
  select * into d from edu_demo.candidatures where id=new.dossier; mat:=new.matricule;
 else
  d:=new;select matricule into mat from edu_demo.cycle32 where dossier=d.id;
 end if;
 if d.etat<>'inscrit' or d.parent is null or mat is null then return new;end if;
 select id into ident from edu_demo.identites41 where site=d.site and matricule=mat;
 if ident is null then return new;end if;
 insert into edu_demo.adultes42(site,nom,email,profil)
 select d.site,'Titulaire du compte',email,id from edu_demo.profils where id=d.parent and site=d.site
 on conflict(site,profil) do nothing;
 select id into personne from edu_demo.adultes42 where site=d.site and profil=d.parent;
 insert into edu_demo.liens42(site,enfant,adulte,relation,droits)
 values(d.site,ident,personne,'Titulaire initial',array['gestion','scolarite','finance','documents']) on conflict do nothing;
 return new;
end;$$;
revoke all on function edu_demo.initial42() from public,anon,authenticated;
create trigger titulaire42 after update of confirmation on edu_demo.cycle32 for each row execute function edu_demo.initial42();
create trigger rattachement42 after update of parent on edu_demo.candidatures for each row execute function edu_demo.initial42();
insert into edu_demo.adultes42(site,nom,email,profil)
select distinct u.site,'Titulaire du compte',p.email,p.id from edu_demo.parcours41 u join edu_demo.profils p on p.id=u.parent and p.site=u.site;
insert into edu_demo.liens42(site,enfant,adulte,relation,droits)
select distinct u.site,u.identite,a.id,'Titulaire initial',array['gestion','scolarite','finance','documents'] from edu_demo.parcours41 u join edu_demo.adultes42 a on a.profil=u.parent and a.site=u.site;

create function edu_demo.actif42(l edu_demo.liens42) returns boolean language sql stable set search_path='' as $$
 select not l.suspendu and (l.debut is null or l.debut<=timezone('Africa/Casablanca',now())::date)
 and (l.fin is null or l.fin>=timezone('Africa/Casablanca',now())::date)
$$;
create function edu_demo.gestion42(ident bigint,profil_id text) returns boolean language sql stable security definer set search_path='' as $$
 select not exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte
 where l.enfant=ident and a.profil=profil_id and (not edu_demo.actif42(l) or not ('gestion'=any(l.droits))))
$$;
create function edu_demo.dossier42(did bigint,profil_id text) returns boolean language sql stable security definer set search_path='' as $$
 select not exists(select 1 from edu_demo.cycle32 c join edu_demo.candidatures d on d.id=c.dossier join edu_demo.identites41 i on i.site=d.site and i.matricule=c.matricule
 where c.dossier=did and not edu_demo.gestion42(i.id,profil_id))
$$;
revoke all on function edu_demo.actif42(edu_demo.liens42),edu_demo.gestion42(bigint,text),edu_demo.dossier42(bigint,text) from public,anon,authenticated;

-- Le titulaire restreint utilise le portail familial au lieu des fiches historiques complètes.
alter function public.edu_inscription(text,jsonb) rename to inscription41;
alter function public.inscription41(text,jsonb) set schema edu_demo;
alter function public.edu_referentiel(text,jsonb) rename to fiches41;
alter function public.fiches41(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.inscription41(text,jsonb),edu_demo.fiches41(text,jsonb) from public,anon,authenticated;
create function public.edu_inscription(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;r jsonb;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='parent' and (not edu_demo.dossier42((payload->>'id')::bigint,p.id) or not edu_demo.dossier42((payload->>'frere')::bigint,p.id)) then raise exception 'Accès familial restreint';end if;
 r:=edu_demo.inscription41(op,payload);
 if p.fonction='parent' then
 r:=jsonb_set(r,'{rows}',coalesce((select jsonb_agg(x order by ord) from jsonb_array_elements(r->'rows') with ordinality z(x,ord) where edu_demo.dossier42((x->>'id')::bigint,p.id)),'[]'));
 end if;
 return r;
end;$$;
create function public.edu_referentiel(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;r jsonb;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='parent' and not edu_demo.gestion42((payload->>'id')::bigint,p.id) then raise exception 'Accès familial restreint';end if;
 r:=edu_demo.fiches41(op,payload);
 if p.fonction='parent' then
 r:=jsonb_set(r,'{rows}',coalesce((select jsonb_agg(x order by ord) from jsonb_array_elements(r->'rows') with ordinality z(x,ord) where edu_demo.gestion42((x->>'id')::bigint,p.id)),'[]'));
 end if;
 return r;
end;$$;
revoke all on function public.edu_inscription(text,jsonb),public.edu_referentiel(text,jsonb) from public,anon;
grant execute on function public.edu_inscription(text,jsonb),public.edu_referentiel(text,jsonb) to authenticated;

create function edu_demo.piece42(path text,depot boolean) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils p where p.auth_id=auth.uid() and (p.fonction<>'parent' or exists(
 select 1 from edu_demo.parcours41 u join edu_demo.adultes42 a on a.profil=p.id join edu_demo.liens42 l on l.adulte=a.id and l.enfant=u.identite
 join edu_demo.identites41 i on i.id=u.identite
 where u.dossier::text=split_part(path,'/',1) and not i.archive and u.sortie is null and edu_demo.actif42(l)
 and 'documents'=any(l.droits) and (not depot or 'gestion'=any(l.droits)))
 or exists(select 1 from edu_demo.candidatures d where d.id::text=split_part(path,'/',1) and d.parent=p.id and edu_demo.dossier42(d.id,p.id))))
$$;
revoke all on function edu_demo.piece42(text,boolean) from public,anon;
grant execute on function edu_demo.piece42(text,boolean) to authenticated;
create policy lecture42 on storage.objects as restrictive for select to authenticated using(bucket_id<>'edu-inscriptions' or edu_demo.piece42(name,false));
create policy depot42 on storage.objects as restrictive for insert to authenticated with check(bucket_id<>'edu-inscriptions' or edu_demo.piece42(name,true));
create function edu_demo.partage42(path text) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from edu_demo.profils p where p.auth_id=auth.uid() and p.fonction='parent') and edu_demo.piece42(path,false)
$$;
revoke all on function edu_demo.partage42(text) from public,anon;
grant execute on function edu_demo.partage42(text) to authenticated;
create policy partage42 on storage.objects for select to authenticated using(bucket_id='edu-inscriptions' and edu_demo.partage42(name));

create function public.edu_famille(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype;i edu_demo.identites41%rowtype;a edu_demo.adultes42%rowtype;
 f edu_demo.foyers42%rowtype;l edu_demo.liens42%rowtype;admin boolean;staff boolean;
 cle uuid; mail text; raison text:=nullif(btrim(payload->>'motif'),'');detail jsonb:='{}';rd text[];jour date:=timezone('Africa/Casablanca',now())::date;
begin
 select * into p from edu_demo.profils where auth_id=auth.uid();
 if op='lier' then
  select lower(email) into mail from auth.users where id=auth.uid() and email_confirmed_at is not null;
  select h.* into l from edu_demo.invitations42 v join edu_demo.liens42 h on h.id=v.lien join edu_demo.adultes42 aa on aa.id=h.adulte
  where v.code=(payload->>'code')::uuid and v.expire>now() and lower(aa.email)=mail and aa.profil is null and not h.suspendu for update of h,aa,v;
  if l.id is null then raise exception 'Vérifiez votre adresse confirmée et le code familial';end if;
  if p.id is null then
   insert into edu_demo.profils(id,email,site,fonction,auth_id) values(gen_random_uuid()::text,mail,l.site,'parent',auth.uid()) returning * into p;
  end if;
  if p.fonction<>'parent' then raise exception 'Utilisez un compte famille distinct';end if;
  update edu_demo.adultes42 set profil=p.id where id=l.adulte;
  delete from edu_demo.invitations42 where lien in (select id from edu_demo.liens42 where adulte=l.adulte);
  insert into edu_demo.actions42(enfant,lien,acteur,action,motif,detail) values(l.enfant,l.id,p.id,'lier','Compte confirmé','{}');
  return jsonb_build_object('ok',true);
 end if;
 if p.id is null then raise exception 'Compte non rattaché';end if;
 admin:=p.fonction='direction';
 staff:=admin or exists(select 1 from edu_demo.sites where id=p.site and secretaire=p.id);
 if p.fonction='parent' then
  if op<>'lire' then raise exception 'Validation par la direction nécessaire';end if;
  return jsonb_build_object('parent',true,'rows',coalesce((select jsonb_agg(
    jsonb_build_object('id',i1.id,'nom',coalesce(i1.corrections->>'enfant',u.enfant),'ecole',s.nom,'couleur',s.charte->>'couleur',
    'relation',h.relation,'droits',h.droits,'fin',h.fin,'urgence',h.urgence,'retrait',('sortie'=any(h.droits) and not coalesce(g.blocage,false)))
    ||case when 'scolarite'=any(h.droits) then jsonb_build_object('annee',u.annee,'niveau',u.niveau,'classe',u.groupe,'matricule',i1.matricule) else '{}' end
    ||case when 'finance'=any(h.droits) then jsonb_build_object('frais',u.frais,'verse',u.verse) else '{}' end
    ||case when 'documents'=any(h.droits) then jsonb_build_object('pieces',u.pieces,'docs',(select jsonb_object_agg(split_part(o.name,'/',2),o.name order by o.created_at) from storage.objects o where o.bucket_id='edu-inscriptions' and o.name like u.dossier||'/%')) else '{}' end
    order by s.nom,u.enfant)
    from edu_demo.adultes42 aa join edu_demo.liens42 h on h.adulte=aa.id join edu_demo.identites41 i1 on i1.id=h.enfant
    join edu_demo.sites s on s.id=i1.site left join edu_demo.foyers42 g on g.enfant=i1.id
    join lateral (select z.* from edu_demo.parcours41 z where z.identite=i1.id order by z.annee desc limit 1)u on true
    where aa.profil=p.id and edu_demo.actif42(h) and not i1.archive and u.sortie is null and (cardinality(h.droits)>0 or h.urgence is not null)),'[]'));
 end if;
 if not staff then raise exception 'Accès réservé à la direction et au secrétariat délégué';end if;
 if op is distinct from 'lire' then
  select * into i from edu_demo.identites41 where id=(payload->>'enfant')::bigint and site=p.site and not archive for update;
  if i.id is null or not exists(select 1 from edu_demo.parcours41 z where z.identite=i.id and z.sortie is null) then raise exception 'Élève inactif ou indisponible';end if;
  insert into edu_demo.foyers42(enfant) values(i.id) on conflict do nothing;
  select * into strict f from edu_demo.foyers42 where enfant=i.id for update;
  if f.version is distinct from (payload->>'version')::int then raise exception 'Consignes modifiées. Actualisez avant de continuer.';end if;
  if raison is null or length(raison)>400 then raise exception 'Motif ou référence obligatoire';end if;
  if not admin and op not in ('remise','alerte','appel') then raise exception 'Direction requise';end if;
  if op in ('situation','alerte') then
   if op='alerte' then
    update edu_demo.foyers42 set blocage=true where enfant=i.id;
   else
    if length(coalesce(payload->>'situation','')) not between 2 and 80 then raise exception 'Situation requise';end if;
    update edu_demo.foyers42 set situation=payload->>'situation',consigne=left(coalesce(payload->>'consigne',''),500),blocage=coalesce((payload->>'blocage')::boolean,true) where enfant=i.id;
   end if;
   detail:=jsonb_build_object('avant',f.blocage,'blocage',(select blocage from edu_demo.foyers42 where enfant=i.id));
  else
   if op='ajouter' then
    if payload->>'adulte' is null or payload->>'adulte'='' then
     mail:=nullif(lower(btrim(payload->>'email')),'');
     if mail is not null and (mail !~ '^[^ @]+@[^ @]+[.][^ @]+$' or exists(select 1 from edu_demo.adultes42 where site=p.site and lower(email)=mail)) then raise exception 'Adresse invalide ou déjà connue. Réutilisez le responsable existant.';end if;
     insert into edu_demo.adultes42(site,nom,tel,email) values(p.site,btrim(payload->>'nom'),nullif(btrim(payload->>'tel'),''),mail) returning * into a;
    else
     select * into strict a from edu_demo.adultes42 where id=(payload->>'adulte')::bigint and site=p.site;
    end if;
    insert into edu_demo.liens42(site,enfant,adulte,relation) values(p.site,i.id,a.id,btrim(payload->>'relation')) returning * into l;
   else
    select * into l from edu_demo.liens42 where id=(payload->>'lien')::bigint and enfant=i.id for update;
    if l.id is null then raise exception 'Lien introuvable';end if;
    select * into strict a from edu_demo.adultes42 where id=l.adulte;
   end if;
   if op in ('ajouter','modifier') then
    if op='modifier' then
     update edu_demo.adultes42 set nom=btrim(payload->>'nom'),tel=nullif(btrim(payload->>'tel'),'') where id=a.id returning * into a;
    end if;
    rd:=array(select distinct jsonb_array_elements_text(payload->'droits'));
    if 'gestion'=any(rd) and (not exists(select 1 from edu_demo.parcours41 u where u.identite=i.id and u.parent=a.profil)
       or not(rd @> array['finance','scolarite','documents'])) then raise exception 'Gestion complète réservée au titulaire avec scolarité, documents et finances';end if;
    if nullif(payload->>'urgence','') is not null and a.tel is null then raise exception 'Un téléphone est requis pour les urgences';end if;
    if a.tel is null and exists(select 1 from edu_demo.liens42 h where h.adulte=a.id and h.id<>l.id and h.urgence is not null) then raise exception 'Téléphone requis pour la fratrie';end if;
    update edu_demo.liens42 set relation=btrim(payload->>'relation'),droits=rd,urgence=nullif(payload->>'urgence','')::int,
     debut=nullif(payload->>'debut','')::date,fin=nullif(payload->>'fin','')::date where id=l.id;
    detail:=jsonb_build_object('avant',l.droits,'apres',rd,'fin',payload->>'fin');
   elsif op in ('suspendre','retablir') then
    update edu_demo.liens42 set suspendu=(op='suspendre') where id=l.id;
    delete from edu_demo.invitations42 where lien=l.id;
   elsif op='inviter' then
    if a.profil is not null or a.email is null or l.suspendu then raise exception 'Lien déjà actif, suspendu ou sans e-mail';end if;
    insert into edu_demo.invitations42(lien) values(l.id) on conflict(lien) do update set code=gen_random_uuid(),expire=excluded.expire returning code into cle;
   elsif op='remise' then
    if f.blocage or not edu_demo.actif42(l) or not ('sortie'=any(l.droits)) or payload->>'controle' is distinct from 'oui' then raise exception 'Remise bloquée. Vérifiez les droits et les consignes avec la direction.';end if;
    if exists(select 1 from edu_demo.actions42 h where h.enfant=i.id and h.action='remise' and timezone('Africa/Casablanca',h.instant)::date=jour) then raise exception 'Sortie déjà enregistrée aujourd’hui';end if;
    detail:=jsonb_build_object('nom',a.nom,'relation',l.relation);
   elsif op='appel' and l.urgence is not null and edu_demo.actif42(l) then
    detail:=jsonb_build_object('priorite',l.urgence);
   else raise exception 'Action indisponible';end if;
  end if;
  update edu_demo.foyers42 set version=version+1 where enfant=i.id;
  insert into edu_demo.actions42(enfant,lien,acteur,action,motif,detail) values(i.id,l.id,p.id,op,raison,detail);
 end if;
 return jsonb_build_object('admin',admin,'cle',cle,
 'adultes',case when admin then (select coalesce(jsonb_agg(jsonb_build_object('id',aa.id,'nom',aa.nom,'tel',aa.tel) order by aa.nom),'[]') from edu_demo.adultes42 aa where aa.site=p.site) end,
 'rows',coalesce((select jsonb_agg(jsonb_build_object(
 'id',i1.id,'nom',coalesce(i1.corrections->>'enfant',u.enfant),'matricule',i1.matricule,'classe',u.groupe,
 'version',coalesce(g.version,1),'situation',case when admin then g.situation end,'consigne',g.consigne,'blocage',coalesce(g.blocage,false),
 'source',case when admin then jsonb_build_object('pere',u.fiche->>'pere','mere',u.fiche->>'mere','tuteur',u.fiche->>'tuteur','urgence',u.fiche->>'urgence') end,
 'sorti',exists(select 1 from edu_demo.actions42 h where h.enfant=i1.id and h.action='remise' and timezone('Africa/Casablanca',h.instant)::date=jour),
 'liens',coalesce((select jsonb_agg((to_jsonb(h)-'site')||jsonb_build_object('nom',aa.nom,'tel',aa.tel,'email',case when admin then aa.email end,'connecte',aa.profil is not null,'actif',edu_demo.actif42(h),
 'titulaire',aa.profil=u.parent,'autres',case when admin then (select jsonb_agg(i2.matricule) from edu_demo.liens42 h2 join edu_demo.identites41 i2 on i2.id=h2.enfant where h2.adulte=h.adulte and h2.enfant<>i1.id) end)
 order by h.urgence nulls last,aa.nom) from edu_demo.liens42 h join edu_demo.adultes42 aa on aa.id=h.adulte where h.enfant=i1.id),'[]'),
 'journal',case when admin then (select jsonb_agg(to_jsonb(h) order by h.id desc) from edu_demo.actions42 h where h.enfant=i1.id) end)
 order by u.enfant,i1.id) from edu_demo.identites41 i1 join lateral (select z.* from edu_demo.parcours41 z where z.identite=i1.id order by z.annee desc limit 1)u on true
 left join edu_demo.foyers42 g on g.enfant=i1.id where i1.site=p.site and not i1.archive and u.sortie is null),'[]'));
exception when unique_violation then raise exception 'Lien ou responsable déjà enregistré';
end;$$;
revoke all on function public.edu_famille(text,jsonb) from public,anon;
grant execute on function public.edu_famille(text,jsonb) to authenticated;
