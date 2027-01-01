begin;
create table edu_saas13.invitations152 (
 id uuid primary key default gen_random_uuid(), site text not null references edu_demo.sites,
 email text not null check(email=lower(btrim(email))), fonction text not null check(fonction in ('direction','secretariat','enseignant','surveillance','parent','eleve')),
 etat text not null default 'preparee' check(etat in ('preparee','envoyee','active','annulee')),
 created_at timestamptz not null default now(), unique(site,email)
);
alter table edu_saas13.invitations152 enable row level security;
revoke all on edu_saas13.invitations152 from public,anon,authenticated;

create function edu_saas13.provisionner152(op text,p jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare c edu_saas13.clients%rowtype; s edu_saas13.sites%rowtype;
 i edu_saas13.invitations152%rowtype; uid uuid:=auth.uid(); mail text; sid text; cid text;
begin
 if uid is null then raise exception 'Connexion requise' using errcode='42501';end if;
 if op='accepter' then
  select lower(email) into mail from auth.users where id=uid and email_confirmed_at is not null;
  if mail is null then raise exception 'Adresse non confirmée' using errcode='42501';end if;
  select * into i from edu_saas13.invitations152 where id=(p->>'id')::uuid and email=mail and etat in ('preparee','envoyee','active') for update;
  if not found then raise exception 'Invitation invalide' using errcode='42501';end if;
  if exists(select from edu_demo.profils where auth_id=uid and (site<>i.site or fonction<>i.fonction)) then
   raise exception 'Compte déjà associé à un autre profil' using errcode='42501';end if;
  insert into edu_demo.profils(id,email,fonction,site,auth_id)
  values(i.site||'-'||uid::text,mail,i.fonction,i.site,uid)
  on conflict(id) do nothing;
  if not exists(select from edu_demo.profils where auth_id=uid and site=i.site and fonction=i.fonction) then raise exception 'Profil incompatible';end if;
  update edu_saas13.invitations152 set etat='active' where id=i.id;
  return jsonb_build_object('etat','active');
 end if;
 if not edu_saas13.est_super_admin() then raise exception 'Accès refusé' using errcode='42501';end if;
 if op='creer_client' then
  insert into edu_saas13.clients(nom,type_client) values(p->>'nom',p->>'type_client') returning * into c;
  cid:='saas-'||c.id;
  insert into edu_demo.clients(id,nom,type_client) values(cid,c.nom,c.type_client);
  return jsonb_build_object('client',c.id,'code',cid);
 elsif op='creer_site' then
  select * into strict c from edu_saas13.clients where id=(p->>'client')::bigint and actif for update;
  sid:=lower(btrim(p->>'code'));
  if sid is null or sid !~ '^[a-z][a-z0-9-]{2,39}$' then raise exception 'Code invalide';end if;
  insert into edu_demo.sites(id,client,nom) values(sid,'saas-'||c.id,p->>'nom');
  insert into edu_saas13.sites(client,nom,code,actif) values(c.id,p->>'nom',sid,false) returning * into s;
  return jsonb_build_object('site',s.id,'code',sid);
 elsif op='preparer_invitation' then
  select * into strict s from edu_saas13.sites where id=(p->>'site')::bigint for update;
  mail:=lower(btrim(p->>'email'));
  if mail is null or mail !~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$' then raise exception 'Adresse invalide';end if;
  insert into edu_saas13.invitations152(site,email,fonction) values(s.code,mail,'direction')
  on conflict(site,email) do update set etat=case when invitations152.etat='annulee' then 'preparee' else invitations152.etat end
  returning * into i;
  return to_jsonb(i);
 elsif op='marquer_envoyee' then
  update edu_saas13.invitations152 set etat='envoyee' where id=(p->>'id')::uuid and etat='preparee';
  return jsonb_build_object('ok',true);
 elsif op='activer_site' then
  select * into strict s from edu_saas13.sites where id=(p->>'site')::bigint for update;
  if not exists(select from edu_demo.profils where site=s.code and fonction='direction' and auth_id is not null) then raise exception 'Direction confirmée requise';end if;
  update edu_saas13.sites set actif=true,responsable_initial=(select id from edu_demo.profils where site=s.code and fonction='direction' and auth_id is not null order by id limit 1) where id=s.id;
  insert into edu_saas13.activation(site,actif,actif_le,acteur) values(s.id,true,now(),(select id from edu_saas13.administrateurs where auth_id=uid and actif))
  on conflict(site) do update set actif=true,actif_le=now(),acteur=excluded.acteur;
  return jsonb_build_object('ok',true);
 end if;
 raise exception 'Opération inconnue';
end;$$;
revoke all on function edu_saas13.provisionner152(text,jsonb) from public,anon;
grant execute on function edu_saas13.provisionner152(text,jsonb) to authenticated;
create function public.edu_provisionner152(op text,payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_saas13.provisionner152(op,payload);$$;
revoke all on function public.edu_provisionner152(text,jsonb) from public,anon;
grant execute on function public.edu_provisionner152(text,jsonb) to authenticated;
-- Les portées non filtrées par les RPC ne doivent jamais accorder des droits implicites.
alter function edu_saas13.verifier151(text,text) rename to verifier_base152;
create function edu_saas13.verifier151(m text,op text) returns void
language plpgsql security definer set search_path='' as $$
begin
 if m<>'config12' and exists(
  select from edu_cfg12.role_assignments a join edu_cfg12.roles r on r.id=a.role
  join edu_demo.profils p on p.id=a.profil and p.site=r.site
  where p.auth_id=auth.uid() and a.portee<>'etablissement' and a.actif and r.actif
  and current_date between a.date_debut and coalesce(a.date_fin,'infinity'::date)
  and current_date between r.date_debut and coalesce(r.date_fin,'infinity'::date)
 ) then raise exception 'Portée fine indisponible pour ce profil' using errcode='42501';end if;
 perform edu_saas13.verifier_base152(m,op);
end;$$;
revoke all on function edu_saas13.verifier151(text,text),edu_saas13.verifier_base152(text,text) from public,anon,authenticated;
commit;
