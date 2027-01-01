begin;
create unique index site_unique151 on edu_saas13.sites(code);
alter table edu_saas13.sites add check(code=btrim(code) and code<>'');
alter table edu_saas13.abonnements add check(date_fin is null or date_fin>=date_debut);
alter table edu_cfg12.roles add check(date_fin is null or date_fin>=date_debut);
alter table edu_cfg12.role_assignments add check(date_fin is null or date_fin>=date_debut);
create function edu_saas13.normaliser151() returns trigger language plpgsql set search_path='' as $$
begin
 new.modules:=array(select distinct lower(btrim(m)) from unnest(new.modules) m order by 1);
 if not new.modules <@ array['organisation','affectations','planning','cours','notes','finance','communication','services','rh']::text[] then
  raise exception 'Module inconnu';
 end if;
 return new;
end;$$;
create trigger modules151 before insert or update of modules on edu_saas13.abonnements
 for each row execute function edu_saas13.normaliser151();

create function edu_saas13.verifier151(m text,op text) returns void
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; s edu_saas13.sites%rowtype; action_requise text;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 select * into s from edu_saas13.sites where code=p.site;
 -- Les anciens sites sans entrée catalogue conservent les règles V15.
 if found then
  if not s.actif or not exists(select from edu_saas13.clients where id=s.client and actif)
   or not exists(select from edu_saas13.activation where site=s.id and actif)
   or not exists(select from edu_demo.profils where id=s.responsable_initial and site=p.site and fonction='direction')
   then raise exception 'Site non activé ou suspendu' using errcode='42501';end if;
  if not exists(select from edu_saas13.abonnements a where a.client=s.client and a.etat='actif'
    and current_date>=a.date_debut and (a.date_fin is null or current_date<=a.date_fin)
    and (m='config12' or m=any(a.modules)))
   then raise exception 'Module hors abonnement' using errcode='42501';end if;
 end if;
 -- Une délégation de site restreint les actions. Elle ne confère aucun droit métier supplémentaire.
 if m='config12' then return;end if;
 action_requise:=case
  when op in ('lire','simuler') then 'consulter'
  when op like 'publier%' then 'publier'
  when op in ('valider','verrouiller','decider_conge') then 'valider'
  when op in ('annuler','archiver','revoquer_destinataire','revoquer_remplacement','suspendre_contrat') then 'annuler'
  when op like 'creer%' or op in ('ajouter','emettre','inscrire','composer','remettre','encaisser','avoir') then 'creer'
  when op in ('modifier','renommer','ordonner','activer','activer_module','exception','pointer','remplacer','corriger','saisir','marquer_lu','calendrier','jour_ouvre') then 'modifier'
  else op end;
 if exists(select from edu_cfg12.role_assignments a join edu_cfg12.roles r on r.id=a.role
  where r.site=p.site and a.profil=p.id and a.portee='etablissement' and a.date_debut<=current_date)
 and not exists(select from edu_cfg12.role_assignments a join edu_cfg12.roles r on r.id=a.role
  join edu_cfg12.role_permissions x on x.role=r.id and x.portee=a.portee
  where r.site=p.site and a.profil=p.id and a.portee='etablissement' and r.actif and a.actif
  and current_date between a.date_debut and coalesce(a.date_fin,'infinity'::date)
  and current_date between r.date_debut and coalesce(r.date_fin,'infinity'::date)
  and x.action=action_requise)
 then raise exception 'Action hors délégation' using errcode='42501';end if;
end;$$;
revoke all on function edu_saas13.verifier151(text,text) from public,anon,authenticated;
-- Le point d'entrée contrôlé devient le seul exécutable par le rôle connecté.
do $$
declare x record;
begin
 for x in select * from (values ('organisation','51','organisation'),('affectations','51','affectations'),
 ('planning','51','planning'),('cours','6','cours'),('notes','7','notes'),('finance','8','finance'),
 ('communication','9','communication'),('services','10','services'),('rh','11','rh'),('config12','12','config')) t(m,v,f)
 loop
 execute format('revoke all on function edu_interne%s.%I(text,jsonb) from public,anon,authenticated',x.v,x.f);
 execute format($sql$
 create function edu_saas13.controle_%s(op text default 'lire',payload jsonb default '{}') returns jsonb
 language plpgsql security definer set search_path='' as $body$
 begin
 perform edu_saas13.verifier151(%L,op);
 return edu_interne%s.%I(op,payload);
 end;$body$;
 revoke all on function edu_saas13.controle_%s(text,jsonb) from public,anon;
 grant execute on function edu_saas13.controle_%s(text,jsonb) to authenticated;
 create or replace function public.edu_%s(op text default 'lire',payload jsonb default '{}') returns jsonb
 language sql security invoker set search_path='' as $body$select edu_saas13.controle_%s(op,payload);$body$;
 $sql$,x.m,x.m,x.v,x.f,x.m,x.m,x.m,x.m);
 end loop;
end;$$;
revoke all on function edu_interne13.contexte() from public,anon,authenticated;
create function edu_saas13.contexte151() returns jsonb language plpgsql security definer set search_path='' as $$
declare ctx jsonb; m text; disponibles text[]:='{}';
begin
 if edu_saas13.est_super_admin() then return jsonb_build_object('role','super_admin');end if;
 if not exists(select from edu_demo.profils where auth_id=auth.uid()) then return '{}'::jsonb;end if;
 perform edu_saas13.verifier151('config12','lire');
 foreach m in array array['organisation','affectations','planning','cours','notes','finance','communication','services','rh'] loop
  begin
   perform edu_saas13.verifier151(m,'lire');
   disponibles:=array_append(disponibles,m);
  exception when insufficient_privilege then null;
  end;
 end loop;
 ctx:=edu_interne13.contexte();
 if not (disponibles && array['organisation','affectations','planning','cours','notes','finance','communication','services']) then
  ctx:=ctx||jsonb_build_object('eleves','[]'::jsonb,'classes','[]'::jsonb);
 elsif not ('finance'=any(disponibles)) then
  ctx:=jsonb_set(ctx,'{eleves}',coalesce((select jsonb_agg(e-'payeur') from jsonb_array_elements(ctx->'eleves') e),'[]'::jsonb));
 end if;
 return ctx||jsonb_build_object('disponibles',disponibles);
end;$$;
revoke all on function edu_saas13.contexte151() from public,anon;
grant execute on function edu_saas13.contexte151() to authenticated;
create or replace function public.edu_contexte() returns jsonb language sql security invoker set search_path='' as $$
 select edu_saas13.contexte151();
$$;
commit;
