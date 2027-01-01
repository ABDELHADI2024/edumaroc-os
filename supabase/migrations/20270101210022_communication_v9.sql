-- V9 · Communication et notifications transactionnelles internes.
-- Clé unique (destinataire, événement), trois tentatives maximum, aucun envoi externe réel.
begin;
create schema if not exists edu_comm9;
revoke all on schema edu_comm9 from public,anon,authenticated;
grant usage on schema edu_comm9 to authenticated;

create table edu_comm9.messages (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 auteur text not null references edu_demo.profils,
 type text not null check(type in ('conversation','annonce','circulaire')),
 objet text not null check(length(objet) between 2 and 180),
 corps text not null check(length(corps) between 1 and 4000),
 cible_classe bigint references edu_demo.classes32,
 cible_fonction text,
 programme_le timestamptz, publie_le timestamptz,
 etat text not null default 'brouillon' check(etat in ('brouillon','programme','publie','annule')),
 created_at timestamptz not null default now()
);

create table edu_comm9.destinataires (
 message bigint not null references edu_comm9.messages on delete cascade,
 profil text not null references edu_demo.profils,
 etat text not null default 'en_attente' check(etat in ('en_attente','remis','lu','revoue')),
 remis_le timestamptz, lu_le timestamptz,
 primary key(message,profil)
);

create table edu_comm9.notifications (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites,
 destinataire text not null references edu_demo.profils,
 cle_evenement text not null,
 source text not null check(source in ('inscriptions','absences','documents','transferts','horaires','devoirs','bulletins','factures','communication')),
 titre text not null check(length(titre) between 2 and 140),
 corps text not null default '',
 etat text not null default 'en_attente' check(etat in ('en_attente','envoye','remis','lu','erreur')),
 tentatives int not null default 0 check(tentatives between 0 and 3),
 dernier_essai timestamptz,
 cree_le timestamptz not null default now(),
 unique(destinataire,cle_evenement)
);
create index notifications_dest_idx on edu_comm9.notifications(destinataire,etat,cree_le desc);

alter table edu_comm9.messages enable row level security;
alter table edu_comm9.destinataires enable row level security;
alter table edu_comm9.notifications enable row level security;
revoke all on edu_comm9.messages,edu_comm9.destinataires,edu_comm9.notifications from public,anon,authenticated;

create schema if not exists edu_interne9;
revoke all on schema edu_interne9 from public,anon,authenticated;
grant usage on schema edu_interne9 to authenticated;

-- Destinataires autorisés : un seul enregistrement par profil, mandat actif vérifié à l'envoi.
create function edu_interne9.destinataires_autorises(p_message bigint) returns table(profil text)
language sql stable security definer set search_path='' as $$
 select distinct q.id from edu_comm9.messages m
 join edu_demo.profils q on q.site=m.site
 where m.id=p_message and (
  (m.cible_fonction is not null and q.fonction=m.cible_fonction)
  or (m.cible_classe is not null and exists(
    select 1 from edu_demo.parcours41 u join edu_demo.liens42 l on l.enfant=u.identite
    join edu_demo.adultes42 a on a.id=l.adulte and a.profil=q.id
    where u.classe=m.cible_classe and u.sortie is null and edu_demo.actif42(l) and q.fonction='parent' and 'scolarite'=any(l.droits)))
    or (m.cible_classe is not null and exists(
    select 1 from edu_demo.parcours41 u where u.classe=m.cible_classe and u.eleve=q.id and u.sortie is null))
 )
$$;
revoke all on function edu_interne9.destinataires_autorises(bigint) from public,anon,authenticated;


create function edu_interne9.communication(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; m edu_comm9.messages%rowtype;
 ref bigint:=(payload->>'ref')::bigint;
 cle text:=nullif(btrim(payload->>'cle'),'');
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='super_admin' then raise exception 'Console plateforme uniquement';end if;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'brouillons',coalesce((select jsonb_agg(to_jsonb(z)) from edu_comm9.messages z where z.auteur=p.id and z.site=p.site and z.etat in ('brouillon','programme')),'[]'),
   'messages',coalesce((select jsonb_agg(to_jsonb(z) order by z.created_at desc)
    from edu_comm9.messages z where z.site=p.site and z.etat='publie' and exists(select from edu_interne9.destinataires_autorises(z.id) a where a.profil=p.id)
     and exists(select 1 from edu_comm9.destinataires d where d.message=z.id and d.profil=p.id
      and d.etat in ('remis','lu'))),'[]'),
   'notifications',coalesce((select jsonb_agg(to_jsonb(z) order by z.cree_le desc)
    from edu_comm9.notifications z where z.destinataire=p.id and z.site=p.site and (z.source<>'communication' or exists(select from edu_comm9.messages mm join lateral edu_interne9.destinataires_autorises(mm.id) a on a.profil=p.id where mm.site=p.site and z.cle_evenement='comm-'||mm.id||'-'||p.id))),'[]'),
   'non_lues',(select count(*) from edu_comm9.notifications where destinataire=p.id and etat<>'lu'));
 end if;
 if op='marquer_lu' then
  if cle is not null then
   update edu_comm9.notifications set etat='lu' where destinataire=p.id and cle_evenement=cle and etat<>'lu';
  else
   update edu_comm9.notifications set etat='lu' where destinataire=p.id and etat<>'lu';
  end if;
  return edu_interne9.communication('lire',payload);
 end if;
 if p.fonction not in ('direction','secretariat','enseignant') then raise exception 'Envoi réservé au personnel habilité';end if;
 if op='composer' then
  if num_nonnulls(nullif(payload->>'classe',''),nullif(payload->>'fonction',''))<>1 then raise exception 'Choisir une classe ou un rôle';end if;
  if nullif(payload->>'classe','') is not null and not exists(select from edu_demo.classes32 where id=(payload->>'classe')::bigint and site=p.site) then raise exception 'Classe hors site';end if;
  if p.fonction='enseignant' and not exists(select from edu_org51.affectations where enseignant=p.id and site=p.site and classe=nullif(payload->>'classe','')::bigint and actif and not archive) then raise exception 'Classe non affectée';end if;
  if payload->>'objet' is null or payload->>'corps' is null then raise exception 'Objet et corps requis';end if;
  insert into edu_comm9.messages(site,auteur,type,objet,corps,cible_classe,cible_fonction,programme_le,etat)
  values(p.site,p.id,coalesce(payload->>'type','annonce'),payload->>'objet',payload->>'corps',
   nullif(payload->>'classe','')::bigint,nullif(payload->>'fonction',''),
   nullif(payload->>'programme_le','')::timestamptz,case when nullif(payload->>'programme_le','') is not null then 'programme' else 'brouillon' end)
  returning * into m;
  insert into edu_comm9.destinataires(message,profil)
  select m.id,x.profil from edu_interne9.destinataires_autorises(m.id)x;
  return edu_interne9.communication('lire','{}')||jsonb_build_object('message',m.id);
 elsif op='revoquer_destinataire' then
  update edu_comm9.destinataires set etat='revoue'
  where exists(select from edu_comm9.messages z where z.site=p.site and z.id=ref and (p.fonction='direction' or z.auteur=p.id)) and message=ref and profil=payload->>'profil' and etat='en_attente';
  return edu_interne9.communication('lire',payload);
 elsif op='publier' then
  select * into m from edu_comm9.messages where id=ref and site=p.site and (p.fonction='direction' or auteur=p.id) and (programme_le is null or programme_le<=now()) and etat in ('brouillon','programme') for update;
  if m.id is null then raise exception 'Message indisponible';end if;
  -- Re-vérification des droits à l'envoi : mandats révoqués entre programmation et envoi.
  delete from edu_comm9.destinataires d where d.message=m.id
   and not exists(select 1 from edu_interne9.destinataires_autorises(m.id)x where x.profil=d.profil);
  update edu_comm9.messages set etat='publie',publie_le=now() where id=m.id;
  insert into edu_comm9.notifications(site,destinataire,cle_evenement,source,titre,corps,etat)
  select m.site,d.profil,'comm-'||m.id||'-'||d.profil,'communication',m.objet,
   'Nouveau message disponible dans votre espace.','remis'
  from edu_comm9.destinataires d where d.message=m.id and d.etat='en_attente'
  on conflict(destinataire,cle_evenement) do nothing;
  update edu_comm9.destinataires set etat='remis',remis_le=now()
  where message=m.id and etat='en_attente' and exists(
   select 1 from edu_comm9.notifications n where n.destinataire=edu_comm9.destinataires.profil
    and n.cle_evenement='comm-'||m.id||'-'||edu_comm9.destinataires.profil);
  return jsonb_build_object('message',m.id,'remis',(select count(*) from edu_comm9.destinataires where message=m.id and etat='remis'));
 else raise exception 'Opération refusée';end if;
end;$$;
revoke all on function edu_interne9.communication(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne9.communication(text,jsonb) to authenticated;
create function public.edu_communication(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne9.communication(op,payload);$$;
revoke all on function public.edu_communication(text,jsonb) from public,anon;
grant execute on function public.edu_communication(text,jsonb) to authenticated;
commit;
