-- V3.3 : paramètres du site, registre et décisions
alter table edu_demo.sites add column charte jsonb not null default '{"couleur":"#08796d","logo":"","prefixe":"","largeur":5}',add column prochain bigint not null default 1;
update edu_demo.sites set charte=charte||jsonb_build_object('prefixe',upper(id),'couleur',case when id='sale' then '#6551a6' else '#08796d' end);
alter table edu_demo.cycle32 add column fermeture text check(fermeture in ('desistement','abandon','annulation')),add column accord jsonb,add column dispense text;
create table edu_demo.evenements33(
 id bigint generated always as identity primary key,site text references edu_demo.sites not null,
 dossier bigint references edu_demo.candidatures,acteur text references edu_demo.profils not null,
 action text not null,details jsonb not null,instant timestamptz not null default clock_timestamp());
create index on edu_demo.evenements33(site,dossier,id);
alter table edu_demo.evenements33 enable row level security;
revoke all on edu_demo.evenements33 from public,anon,authenticated;
create function edu_demo.numero33() returns trigger language plpgsql set search_path='' as $$
declare s edu_demo.sites%rowtype;n text;d edu_demo.candidatures%rowtype;
begin
 if old.matricule is null and new.matricule is not null then
  select * into strict d from edu_demo.candidatures where id=new.dossier;
  loop
   update edu_demo.sites set prochain=prochain+1 where id=d.site returning * into s;
   n:=(s.prochain-1)::text;
   new.matricule:=coalesce(nullif(s.charte->>'prefixe',''),upper(s.id))||'-'||lpad(n,greatest(length(n),(s.charte->>'largeur')::int),'0');
   exit when not exists(select 1 from edu_demo.cycle32 v join edu_demo.candidatures u on u.id=v.dossier where u.site=s.id and v.matricule=new.matricule);
  end loop;
 end if;
 return new;
end;$$;
revoke all on function edu_demo.numero33() from public,anon,authenticated;
create trigger numero33 before update of matricule on edu_demo.cycle32 for each row execute function edu_demo.numero33();
alter function public.edu_inscription(text,jsonb) rename to moteur32;
alter function public.moteur32(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.moteur32(text,jsonb) from public,anon,authenticated;
create function public.edu_inscription(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;d edu_demo.candidatures%rowtype;c edu_demo.cycle32%rowtype;
 s edu_demo.sites%rowtype;r jsonb;detail jsonb:='{}';motif text:=nullif(btrim(payload->>'motif'),'');
 signataire text:=nullif(btrim(payload->>'signataire'),'');direction bool; local_op text:=op;
 ident bigint:=(payload->>'id')::bigint;ancienne text;seuil numeric(10,2);
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 direction:=p.fonction='direction';
 if op is distinct from 'lire' then
  perform pg_advisory_xact_lock(327001);
  if ident is not null then
   select * into d from edu_demo.candidatures where id=ident and site=p.site and (parent=p.id or (etat<>'brouillon' and (direction or exists(select 1 from edu_demo.sites where id=p.site and secretaire=p.id)))) for update;
   if d.id is null or d.version is distinct from (payload->>'version')::int then raise exception 'Actualisez le dossier';end if;
   select * into strict c from edu_demo.cycle32 where dossier=ident for update;
   if c.sortie is not null then raise exception 'Ce dossier est clôturé';end if;
   if op='tarif' and c.accord is not null then raise exception 'Retirez le contrat avec motif avant de changer le tarif';end if;
  end if;
  if op='charte' then
   if not direction or coalesce(payload->>'couleur','') !~ '^#[0-9A-Fa-f]{6}$' or coalesce(payload->>'prefixe','') !~ '^[A-Z0-9-]{1,15}$'
   or coalesce((payload->>'largeur')::int,0) not between 2 and 10 or coalesce((payload->>'prochain')::bigint,0) not between 1 and 9999999999
   or length(payload->>'logo')>180000 or (coalesce(payload->>'logo','')<>'' and payload->>'logo' !~ '^data:image/png;base64,[A-Za-z0-9+/]+=*$') then raise exception 'Vérifiez la charte et le format du matricule';end if;
   update edu_demo.sites set charte=jsonb_build_object('couleur',payload->>'couleur','logo',coalesce(payload->>'logo',''),'prefixe',payload->>'prefixe','largeur',(payload->>'largeur')::int),prochain=(payload->>'prochain')::bigint where id=p.site and prochain<=(payload->>'prochain')::bigint;
   if not found then raise exception 'La séquence ne peut pas reculer. Actualisez.';end if;
   local_op:='lire';detail:=payload-'logo';
  elsif op in ('desistement','abandon','annulation','derogation','signer','contresigner','resilier') then
   if d.id is null or not(direction or (p.fonction='parent' and d.parent=p.id)) then raise exception 'Accès refusé';end if;
   if op not in ('signer','contresigner') and (motif is null or length(motif)>500) then raise exception 'Motif obligatoire, 500 caractères maximum';end if;
   if op in ('desistement','abandon','annulation') then
    if not ((op='desistement' and d.etat in ('brouillon','envoye','complement','verifie','admis')) or (direction and op in ('abandon','annulation') and d.etat='inscrit')) then raise exception 'Clôture indisponible';end if;
    if exists(select 1 from edu_demo.candidatures u join edu_demo.cycle32 v on v.dossier=u.id where (u.origine=d.id or v.entree=d.id) and v.sortie is null and u.etat<>'refuse') then raise exception 'Clôturez d’abord le dossier lié';end if;
    delete from edu_demo.acces32 where dossier=d.id;
    delete from edu_demo.transfert32 where dossier=d.id and cible is null;
    update edu_demo.transfert32 set expiration=now(),cible=null where cible=d.id;
    update edu_demo.cycle32 set sortie=now(),fermeture=op,attente=null,souhait=null where dossier=d.id;
    detail:=jsonb_build_object('motif',motif,'verse',c.verse,'etat',d.etat);
   elsif op='derogation' then
    seuil:=(payload->>'minimum')::numeric;
    if not direction or d.etat<>'admis' or seuil is null or seuil<0 or seuil>=c.minimum or c.accord is not null then raise exception 'Le nouveau seuil doit être inférieur et le contrat non signé';end if;
    update edu_demo.cycle32 set minimum=seuil,dispense=motif where dossier=d.id;
    detail:=jsonb_build_object('motif',motif,'avant',c.minimum,'apres',seuil);
   elsif op='resilier' then
    if not direction or c.accord is null then raise exception 'Retrait indisponible';end if;
    detail:=jsonb_build_object('motif',motif,'archive',c.accord);
    update edu_demo.cycle32 set accord=null where dossier=d.id;
   else
    if d.etat not in ('admis','inscrit') or coalesce(length(signataire),0) not between 2 and 100 or payload->>'accord' is distinct from 'oui' then raise exception 'Vérifiez le nom et le consentement';end if;
    if op='signer' then
     if p.fonction<>'parent' or d.parent is distinct from p.id or c.accord is not null or (payload->>'frais')::numeric is distinct from c.frais or (payload->>'minimum')::numeric is distinct from c.minimum or payload->>'conditions' is distinct from c.conditions then raise exception 'Contrat indisponible ou modifié';end if;
     update edu_demo.cycle32 set accord=jsonb_build_object('parent',signataire,'date_parent',now(),'frais',c.frais,'minimum',c.minimum,'conditions',c.conditions,'enfant',d.enfant,'annee',d.annee,'niveau',d.niveau,'revision',d.version) where dossier=d.id;
    else
     if not direction or c.accord is null or c.accord?'direction' then raise exception 'Signature parentale requise';end if;
     update edu_demo.cycle32 set accord=accord||jsonb_build_object('direction',signataire,'date_direction',now()) where dossier=d.id;
    end if;
    detail:=jsonb_build_object('signataire',signataire);
   end if;
   update edu_demo.candidatures set version=version+1,modifie=now() where id=d.id;
   local_op:='lire';
  else
   detail:=jsonb_strip_nulls(jsonb_build_object('motif',left(motif,500),'classe',payload->>'classe','reference',payload->>'reference','montant',payload->>'montant','frais',payload->>'frais','minimum',payload->>'minimum','destination',payload->>'destination','fonction',payload->>'fonction','capacite',payload->>'capacite','nom',payload->>'nom'));
  end if;
 end if;
 r:=edu_demo.moteur32(local_op,case when local_op='lire' then '{}'::jsonb else payload end);
 if op<>'lire' then
  if op in ('placer','inscrit') then
   detail:=detail||(select jsonb_build_object('affectation',v.classe,'attente',v.attente is not null,'matricule',v.matricule) from edu_demo.cycle32 v where v.dossier=ident);
  end if;
  insert into edu_demo.evenements33(site,dossier,acteur,action,details) values(p.site,ident,p.id,op,detail);
 end if;
 select * into strict s from edu_demo.sites where id=p.site;
 return r||jsonb_build_object('charte',s.charte,'prochain',case when direction then s.prochain end,
 'historique',case when direction then coalesce((select jsonb_agg(to_jsonb(z)) from (select id,instant,action,acteur,dossier,details-'archive' as details from edu_demo.evenements33 where site=p.site order by id desc limit 150)z),'[]') end,
 'rows',coalesce((select jsonb_agg(item||jsonb_build_object('cloture',v.fermeture,'traces',case when direction then (select jsonb_agg(jsonb_build_object('action',e.action,'acteur',e.acteur,'date',e.instant,'details',e.details-'archive') order by e.id desc) from edu_demo.evenements33 e where e.dossier=v.dossier and e.site=p.site) end) order by ord)
 from jsonb_array_elements(r->'rows') with ordinality l(item,ord) join edu_demo.cycle32 v on v.dossier=(item->>'id')::bigint),'[]'));
end;$$;
revoke all on function public.edu_inscription(text,jsonb) from public,anon;
grant execute on function public.edu_inscription(text,jsonb) to authenticated;
create function edu_demo.ouvert33(chemin text) returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from edu_demo.cycle32 where dossier::text=split_part(chemin,'/',1) and sortie is null)$$;
revoke all on function edu_demo.ouvert33(text) from public,anon;
grant execute on function edu_demo.ouvert33(text) to authenticated;
create policy dossier_ouvert33 on storage.objects as restrictive for insert to authenticated with check(bucket_id<>'edu-inscriptions' or edu_demo.ouvert33(name));
