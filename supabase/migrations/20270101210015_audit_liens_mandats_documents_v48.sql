-- V4.8 · Tranche 1 · Audit des liens Auth, mandats par enfant et documents.
-- Schéma d'audit isolé, lecture seule et révocations bornées au site du demandeur.
-- Contrôle de auth.uid() sur chaque fonction, aucun secret ni donnée d'un autre client.
begin;
create schema if not exists edu_audit48;
revoke all on schema edu_audit48 from public, anon, authenticated;
grant usage on schema edu_audit48 to authenticated;

-- 1. Liens Auth <-> profils du site du demandeur uniquement.
create or replace function edu_audit48.audit_auth_profils() returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  return jsonb_build_object(
    'site', p.site,
    'auth_sans_profil', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',a.id,'email',a.email,'cree',a.created_at,'confirme',a.email_confirmed_at
      ))
      from auth.users a
      where exists(
        select 1 from edu_demo.adultes42 x
        where x.site=p.site and x.profil is null and lower(x.email)=lower(a.email)
      ) and not exists(select 1 from edu_demo.profils q where q.auth_id=a.id)
    ),'[]'),
    'profils_sans_auth', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',q.id,'email',q.email,'fonction',q.fonction,'site',q.site
      ))
      from edu_demo.profils q
      where q.site=p.site and q.auth_id is null
    ),'[]'),
    'profils_email_non_confirme', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',q.id,'email',q.email,'fonction',q.fonction,'site',q.site,'confirme',a.email_confirmed_at
      ))
      from edu_demo.profils q
      join auth.users a on a.id=q.auth_id
      where q.site=p.site and a.email_confirmed_at is null
    ),'[]')
  );
end;
$$;
revoke all on function edu_audit48.audit_auth_profils() from public, anon, authenticated;
grant execute on function edu_audit48.audit_auth_profils() to authenticated;

-- 2. Mandats par enfant : liens expires, liens suspendus, liens documentaires obsoletes.
create or replace function edu_audit48.audit_mandats_enfant(p_identite bigint) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; i edu_demo.identites41%rowtype;
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  select * into i from edu_demo.identites41 where id=p_identite and site=p.site;
  if i.id is null then return jsonb_build_object('site',p.site,'acces','refuse','mandats',null);end if;
  return jsonb_build_object(
    'site', p.site,
    'acces','autorise',
    'liens_expires', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',l.id,'adulte',a.nom,'email',a.email,'relation',l.relation,'droits',l.droits,
        'fin',l.fin,'suspendu',l.suspendu,'compte_connecte',a.profil is not null
      ))
      from edu_demo.liens42 l
      join edu_demo.adultes42 a on a.id=l.adulte
      where l.enfant=p_identite and l.fin is not null and l.fin < timezone('Africa/Casablanca',now())::date
    ),'[]'),
    'liens_suspendus', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',l.id,'adulte',a.nom,'email',a.email,'relation',l.relation,'droits',l.droits,
        'suspendu',l.suspendu,'debut',l.debut,'fin',l.fin,'compte_connecte',a.profil is not null
      ))
      from edu_demo.liens42 l
      join edu_demo.adultes42 a on a.id=l.adulte
      where l.enfant=p_identite and l.suspendu
    ),'[]'),
    'liens_documents_obsoletes', coalesce((
      select jsonb_agg(jsonb_build_object(
        'user_id',dl.user_id,'student_ref',dl.student_ref,'relationship',dl.relationship,'active',dl.active,
        'raison','mandat familial suspendu ou expire'
      ))
      from public.edu_doc_student_links dl
      join edu_demo.profils q on q.auth_id=dl.user_id
      join edu_demo.adultes42 a on a.profil=q.id
      join edu_demo.liens42 l on l.adulte=a.id and l.enfant=p_identite
      where dl.active and dl.school_id=p.site and dl.student_ref=p_identite::text and not edu_demo.actif42(l)
    ),'[]')
  );
end;
$$;
revoke all on function edu_audit48.audit_mandats_enfant(bigint) from public, anon, authenticated;
grant execute on function edu_audit48.audit_mandats_enfant(bigint) to authenticated;

-- 3. Documents du site : orphelins, sans version, brouillons exposes, enfants archives.
create or replace function edu_audit48.audit_documents() returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  return jsonb_build_object(
    'site', p.site,
    'documents_orphelins', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',d.id,'titre',d.title,'student_ref',d.student_ref,'site_id',d.site_id,'status',d.status,'confidentialite',d.confidentiality
      ))
      from public.edu_documents d
      where d.site_id=p.site and d.confidentiality<>'medical' and d.scope='student'
        and not exists(
          select 1 from edu_demo.fiches47 f
          where f.id::text=d.student_ref and f.site=d.site_id and not f.archive and f.sortie is null
        )
    ),'[]'),
    'documents_sans_version', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',d.id,'titre',d.title,'student_ref',d.student_ref,'site_id',d.site_id,'status',d.status
      ))
      from public.edu_documents d
      where d.site_id=p.site and d.confidentiality<>'medical' and d.current_version_id is null
    ),'[]'),
    'brouillons_visibles', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',d.id,'titre',d.title,'student_ref',d.student_ref,'site_id',d.site_id,'status',d.status,'confidentialite',d.confidentiality
      ))
      from public.edu_documents d
      where d.site_id=p.site and d.confidentiality<>'medical' and d.status='draft' and d.confidentiality='internal'
        and exists(
          select 1 from public.edu_doc_student_links dl
          where dl.student_ref=d.student_ref and dl.school_id=d.school_id and dl.active
        )
    ),'[]'),
    'documents_enfants_archives', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',d.id,'titre',d.title,'student_ref',d.student_ref,'site_id',d.site_id,'status',d.status,'confidentialite',d.confidentiality
      ))
      from public.edu_documents d
      where d.site_id=p.site and d.confidentiality<>'medical' and d.scope='student'
        and exists(
          select 1 from edu_demo.fiches47 f
          where f.id::text=d.student_ref and f.site=d.site_id and f.archive
        )
    ),'[]')
  );
end;
$$;
revoke all on function edu_audit48.audit_documents() from public, anon, authenticated;
grant execute on function edu_audit48.audit_documents() to authenticated;

-- 4. Ecran de detail d'un enfant : compte Parent lie, mandats, documents.
create or replace function edu_audit48.detail_enfant(p_identite bigint) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; i edu_demo.identites41%rowtype;
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  select * into strict i from edu_demo.identites41 where id=p_identite and site=p.site;
  return jsonb_build_object(
    'site', p.site,
    'identite', jsonb_build_object(
      'id',i.id,'site',i.site,'matricule',i.matricule,'archive',i.archive,'version',i.version
    ),
    'auth', coalesce((
      select jsonb_build_object(
        'auth_id',q.auth_id,'email',q.email,'fonction',q.fonction,'site',q.site,
        'lien_auth',q.auth_id is not null,'confirme',a.email_confirmed_at
      )
      from edu_demo.parcours41 u
      join edu_demo.profils q on q.id=u.parent
      left join auth.users a on a.id=q.auth_id
      where u.identite=p_identite and u.sortie is null
      order by u.annee desc, u.dossier desc
      limit 1
    ),'null'),
    'mandats', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',l.id,'adulte',a.nom,'email',a.email,'relation',l.relation,'droits',l.droits,
        'actif',edu_demo.actif42(l),'suspendu',l.suspendu,'debut',l.debut,'fin',l.fin,
        'compte_connecte',a.profil is not null
      ))
      from edu_demo.liens42 l
      join edu_demo.adultes42 a on a.id=l.adulte
      where l.enfant=p_identite
    ),'[]'),
    'documents', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',d.id,'titre',d.title,'categorie',d.category_id,'status',d.status,
        'confidentialite',d.confidentiality,'date',d.document_date,
        'version_courante',d.current_version_id,'mis_a_jour',d.updated_at
      ))
      from public.edu_documents d
      where d.confidentiality<>'medical' and d.scope='student' and d.student_ref=p_identite::text and d.site_id=i.site
    ),'[]')
  );
end;
$$;
revoke all on function edu_audit48.detail_enfant(bigint) from public, anon, authenticated;
grant execute on function edu_audit48.detail_enfant(bigint) to authenticated;

-- 5. Revocation de mandat : suspension d'un lien familial du site du demandeur.
create or replace function edu_audit48.revoquer_mandat_enfant(p_lien bigint, p_motif text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; l edu_demo.liens42%rowtype;
declare i edu_demo.identites41%rowtype; motif text:=nullif(btrim(p_motif),'');
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  select * into strict l from edu_demo.liens42 where id=p_lien and site=p.site for update;
  select * into strict i from edu_demo.identites41 where id=l.enfant and site=p.site;
  if motif is null or length(motif)>300 then raise exception 'Motif requis';end if;
  if l.suspendu then raise exception 'Mandat deja suspendu';end if;

  insert into edu_demo.actions42(enfant,lien,acteur,action,motif,detail)
  values(l.enfant,l.id,p.id,'revoquer',motif,jsonb_build_object('avant','actif','apres','suspendu'));
  update edu_demo.liens42 set suspendu=true where id=p_lien;
  return jsonb_build_object('ok',true,'lien',p_lien,'etat','suspendu');
end;
$$;
revoke all on function edu_audit48.revoquer_mandat_enfant(bigint,text) from public, anon, authenticated;
grant execute on function edu_audit48.revoquer_mandat_enfant(bigint,text) to authenticated;

-- 6. Reactivation d'un mandat suspendu non expire, meme site.
create or replace function edu_audit48.reactiver_mandat_enfant(p_lien bigint, p_motif text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
  p edu_demo.profils%rowtype;
  l edu_demo.liens42%rowtype;
  i edu_demo.identites41%rowtype;
  motif text:=nullif(btrim(p_motif),'');
  j date:=timezone('Africa/Casablanca',now())::date;
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  select * into strict l from edu_demo.liens42 where id=p_lien and site=p.site for update;
  select * into strict i from edu_demo.identites41 where id=l.enfant and site=p.site;
  if motif is null or length(motif)>300 then raise exception 'Motif requis';end if;
  if not l.suspendu then raise exception 'Mandat pas suspendu';end if;
  if l.fin is not null and l.fin<j then raise exception 'Mandat expire, reactivation impossible';end if;
  insert into edu_demo.actions42(enfant,lien,acteur,action,motif,detail)
  values(l.enfant,l.id,p.id,'reactiver',motif,jsonb_build_object('avant','suspendu','apres','actif'));
  update edu_demo.liens42 set suspendu=false where id=p_lien;
  return jsonb_build_object('ok',true,'lien',p_lien,'etat','actif');
end;
$$;
revoke all on function edu_audit48.reactiver_mandat_enfant(bigint,text) from public, anon, authenticated;
grant execute on function edu_audit48.reactiver_mandat_enfant(bigint,text) to authenticated;

-- 7. Revocation d'un lien documentaire du site du demandeur.
create or replace function edu_audit48.revoquer_lien_document(p_user_id uuid, p_student_ref text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; cnt int; site text;
begin
  select * into strict p from edu_demo.profils where auth_id=auth.uid() and fonction='direction';
  select school_id into site from public.edu_doc_student_links where user_id=p_user_id and student_ref=p_student_ref and active and school_id=p.site;
  if site is distinct from p.site then raise exception 'Lien documentaire indisponible';end if;
  update public.edu_doc_student_links set active=false
  where user_id=p_user_id and student_ref=p_student_ref and active and school_id=p.site;
  get diagnostics cnt = row_count;
  if cnt=0 then raise exception 'Lien documentaire deja desactive';end if;
  insert into edu_demo.actions42(enfant,acteur,action,motif,detail)
  values(p_student_ref::bigint,p.id,'revoquer_document','Retrait du lien documentaire',jsonb_build_object('compte',p_user_id));
  return jsonb_build_object('ok',true,'user_id',p_user_id,'student_ref',p_student_ref,'active',false);
end;
$$;
revoke all on function edu_audit48.revoquer_lien_document(uuid,text) from public, anon, authenticated;
grant execute on function edu_audit48.revoquer_lien_document(uuid,text) to authenticated;

grant usage on schema edu_audit48 to authenticated;
create function public.edu_audit48(op text,payload jsonb default '{}') returns jsonb
language plpgsql security invoker set search_path='' as $$
begin
 case op
 when 'audit_auth_profils' then return edu_audit48.audit_auth_profils();
 when 'audit_documents' then return edu_audit48.audit_documents();
 when 'detail_enfant' then return edu_audit48.detail_enfant((payload->>'identite')::bigint)||edu_audit48.audit_mandats_enfant((payload->>'identite')::bigint);
 when 'revoquer_mandat_enfant' then return edu_audit48.revoquer_mandat_enfant((payload->>'lien')::bigint,payload->>'motif');
 when 'reactiver_mandat_enfant' then return edu_audit48.reactiver_mandat_enfant((payload->>'lien')::bigint,payload->>'motif');
 when 'revoquer_lien_document' then return edu_audit48.revoquer_lien_document((payload->>'user_id')::uuid,payload->>'student_ref');
 else raise exception 'Action inconnue';
 end case;
end;$$;
revoke all on function public.edu_audit48(text,jsonb) from public,anon;
grant execute on function public.edu_audit48(text,jsonb) to authenticated;
commit;
-- Point de reprise V4.8 tranche 1 : liens Auth, mandats enfant, documents, detail, revocation.
