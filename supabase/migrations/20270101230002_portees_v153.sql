begin;
-- Le périmètre est résolu depuis les affectations serveur, jamais depuis un site fourni par le client.
create function edu_saas13.portees153() returns jsonb language sql stable security definer set search_path='' as $$
 select coalesce(jsonb_agg(jsonb_build_object('portee',a.portee,'valeur',a.valeur,'actions',
  (select coalesce(jsonb_agg(x.action),'[]') from edu_cfg12.role_permissions x where x.role=r.id and x.portee=a.portee))), '[]')
 from edu_cfg12.role_assignments a join edu_cfg12.roles r on r.id=a.role
 join edu_demo.profils p on p.id=a.profil and p.site=r.site
 where p.auth_id=auth.uid() and a.portee<>'etablissement' and a.actif and r.actif
 and current_date between a.date_debut and coalesce(a.date_fin,'infinity'::date)
 and current_date between r.date_debut and coalesce(r.date_fin,'infinity'::date);
$$;
revoke all on function edu_saas13.portees153() from public,anon,authenticated;
create function edu_saas13.autorise153(sc jsonb,cl text,enf text,act text) returns boolean
language sql stable set search_path='' as $$
 select exists(select from jsonb_array_elements(sc) s where (s->'actions') ? act and
 ((s->>'portee'='classe' and s->>'valeur'=cl) or (s->>'portee'='enfant' and s->>'valeur'=enf)));
$$;
revoke all on function edu_saas13.autorise153(jsonb,text,text,text) from public,anon,authenticated;

alter function edu_saas13.verifier151(text,text) rename to verifier_strict153;
create function edu_saas13.verifier151(m text,op text) returns void
language plpgsql security definer set search_path='' as $$
declare sc jsonb:=edu_saas13.portees153();
begin
 if jsonb_array_length(sc)>0 and m<>'config12' then
  if m not in ('planning','cours','notes') or not (op='lire' or (m='notes' and op='saisir') or (m='notes' and op='creer_evaluation') or (m='cours' and op='creer_devoir') or (m='planning' and op='creer')) then
   raise exception 'Opération hors portée disponible' using errcode='42501';end if;
  perform edu_saas13.verifier_base152(m,op);
  return;
 end if;
 perform edu_saas13.verifier_strict153(m,op);
end;$$;
revoke all on function edu_saas13.verifier151(text,text),edu_saas13.verifier_strict153(text,text) from public,anon,authenticated;

create function edu_saas13.filtrer153(m text,j jsonb) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare sc jsonb:=edu_saas13.portees153(); k text; z jsonb; a jsonb; cl text; enf text; site text;
begin
 if jsonb_array_length(sc)=0 then return j;end if;
 site:=j->>'site';
 if m='planning' then
  select coalesce(jsonb_agg(v),'[]') into a from jsonb_array_elements(j->'seances') v
  where edu_saas13.autorise153(sc,v->>'classe',null,'consulter');
  return jsonb_build_object('site',site,'role',j->>'role','seances',a,'publications','[]'::jsonb);
 end if;
 a:=jsonb_build_object('site',site,'role',j->>'role');
 foreach k in array (case m when 'cours' then array['devoirs','remises'] else array['evaluations','notes','bulletins'] end) loop
  a:=a||jsonb_build_object(k,coalesce((
   select jsonb_agg(v) from jsonb_array_elements(j->k) v
   left join edu_cours6.devoirs d on m='cours' and k='remises' and d.id::text=v->>'devoir'
   left join edu_notes7.evaluations e on m='notes' and k='notes' and e.id::text=v->>'evaluation'
   where edu_saas13.autorise153(sc,
    coalesce(v->>'classe',d.classe::text,e.classe::text,(select u.classe::text from edu_demo.parcours41 u where u.identite::text=v->>'identite' and u.sortie is null limit 1)),
    v->>'identite','consulter')
  ),'[]'::jsonb));
 end loop;
 return a;
end;$$;
revoke all on function edu_saas13.filtrer153(text,jsonb) from public,anon,authenticated;
-- Pour une écriture ciblée, résoudre les identifiants depuis les tables du site.
create function edu_saas13.verifier_cible153(m text,op text,p jsonb) returns void
language plpgsql security definer set search_path='' as $$
declare sc jsonb:=edu_saas13.portees153(); v_site text; cl text; enf text; act text;
begin
 if jsonb_array_length(sc)=0 or op='lire' then return;end if;
 select p2.site into strict v_site from edu_demo.profils p2 where p2.auth_id=auth.uid();
 act:=case when op='saisir' then 'modifier' else 'creer' end;
 if m='notes' and op='saisir' then
  select e.classe::text,u.identite::text into cl,enf from edu_notes7.evaluations e
  join edu_demo.parcours41 u on u.classe=e.classe and u.sortie is null
  where e.site=v_site and e.id=(p->>'ref')::bigint and u.identite=(p->>'enfant')::bigint;
 elsif (m='notes' and op='creer_evaluation') or (m='cours' and op='creer_devoir') or (m='planning' and op='creer') then
  select h.id::text into cl from edu_demo.classes32 h where h.site=v_site and h.id=(p->>'classe')::bigint;
  -- Une création de classe entière exige un mandat classe.
 else raise exception 'Action non disponible' using errcode='42501';end if;
 if cl is null or not edu_saas13.autorise153(sc,cl,enf,act) then
  raise exception 'Cible hors délégation' using errcode='42501';end if;
end;$$;
revoke all on function edu_saas13.verifier_cible153(text,text,jsonb) from public,anon,authenticated;
-- Les points d'entrée privés restent non exécutables par les clients.
create or replace function edu_saas13.controle_planning(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
begin
 perform edu_saas13.verifier151('planning',op);
 perform edu_saas13.verifier_cible153('planning',op,payload);
 return edu_saas13.filtrer153('planning',edu_interne51.planning(op,payload));
end;$$;
create or replace function edu_saas13.controle_cours(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
begin
 perform edu_saas13.verifier151('cours',op);
 perform edu_saas13.verifier_cible153('cours',op,payload);
 return edu_saas13.filtrer153('cours',edu_interne6.cours(op,payload));
end;$$;
create or replace function edu_saas13.controle_notes(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
begin
 perform edu_saas13.verifier151('notes',op);
 perform edu_saas13.verifier_cible153('notes',op,payload);
 return edu_saas13.filtrer153('notes',edu_interne7.notes(op,payload));
end;$$;
-- Le contexte de navigation ne doit pas révéler les enfants hors mandat.
alter function edu_saas13.contexte151() rename to contexte_base153;
create function edu_saas13.contexte151() returns jsonb
language plpgsql security definer set search_path='' as $$
declare j jsonb; sc jsonb:=edu_saas13.portees153(); classes jsonb; enfants jsonb;
begin
 j:=edu_saas13.contexte_base153();
 if jsonb_array_length(sc)=0 then return j;end if;
 select coalesce(jsonb_agg(v),'[]') into classes from jsonb_array_elements(coalesce(j->'classes','[]')) v
 where edu_saas13.autorise153(sc,v->>'id',null,'consulter');
 select coalesce(jsonb_agg(v-'payeur'),'[]') into enfants from jsonb_array_elements(coalesce(j->'eleves','[]')) v
 where edu_saas13.autorise153(sc,v->>'classe',v->>'id','consulter');
 return j||jsonb_build_object('classes',classes,'eleves',enfants,'disponibles',array['planning','cours','notes']);
end;$$;
revoke all on function edu_saas13.contexte151(),edu_saas13.contexte_base153() from public,anon;
grant execute on function edu_saas13.contexte151() to authenticated;
create or replace function public.edu_contexte() returns jsonb language sql stable security invoker set search_path='' as $$
 select edu_saas13.contexte151();
$$;
commit;
