begin;
alter table public.edu_documents
 add column if not exists deleted_by uuid references auth.users(id),
 add column if not exists purge_after timestamptz,
 add column if not exists retention_policy text not null default 'standard',
 add column if not exists duplicate_of uuid references public.edu_documents(id);

alter table public.edu_document_versions
 add column if not exists is_current boolean not null default false;

create index if not exists edu_documents_trash_idx
 on public.edu_documents(school_id,purge_after) where status='deleted';
create index if not exists edu_versions_history_idx
 on public.edu_document_versions(document_id,version_no desc);

create or replace function edu_docs.add_document_version(
 p_document uuid,p_storage_path text,p_original_name text,p_mime text,p_size bigint,p_sha256 text default null
) returns uuid language plpgsql security definer set search_path='' as $$
declare d public.edu_documents%rowtype; v uuid; n integer;
begin
 select * into d from public.edu_documents where id=p_document for update;
 if not found or not edu_docs.can_manage_document(p_document) then
  raise exception 'Document inaccessible ou droits insuffisants' using errcode='42501';
 end if;
 if p_storage_path not like d.school_id||'/'||d.id::text||'/%' then
  raise exception 'Chemin Storage invalide';
 end if;
 if p_mime not in ('application/pdf','image/jpeg','image/png') or p_size<1 or p_size>15728640 then
  raise exception 'Type ou taille de fichier non autorisé';
 end if;
 select coalesce(max(version_no),0)+1 into n from public.edu_document_versions where document_id=p_document;
 insert into public.edu_document_versions(document_id,school_id,storage_path,original_name,mime_type,size_bytes,sha256,uploaded_by,version_no,is_current)
 values(d.id,d.school_id,p_storage_path,p_original_name,p_mime,p_size,p_sha256,(select auth.uid()),n,true)
 returning id into v;
 update public.edu_document_versions set is_current=false where document_id=d.id and id<>v;
 update public.edu_documents set current_version_id=v,updated_by=(select auth.uid()),updated_at=now() where id=d.id;
 insert into public.edu_document_events(document_id,school_id,actor_id,event_type,details)
 values(d.id,d.school_id,(select auth.uid()),'version_added',jsonb_build_object('version',n,'sha256',p_sha256));
 return v;
end $$;

create or replace function edu_docs.move_to_trash(p_document uuid,p_retention_days integer default 30)
returns void language plpgsql security definer set search_path='' as $$
begin
 if p_retention_days<1 or p_retention_days>3650 then raise exception 'Durée invalide'; end if;
 if not edu_docs.can_manage_document(p_document) then raise exception 'Accès refusé' using errcode='42501'; end if;
 update public.edu_documents set status='deleted',deleted_at=now(),deleted_by=(select auth.uid()),
  purge_after=now()+make_interval(days=>p_retention_days),updated_at=now(),updated_by=(select auth.uid())
 where id=p_document and status<>'deleted';
 if not found then raise exception 'Document introuvable ou déjà supprimé'; end if;
 insert into public.edu_document_events(document_id,school_id,actor_id,event_type,details)
 select id,school_id,(select auth.uid()),'deleted',jsonb_build_object('purge_after',purge_after)
 from public.edu_documents where id=p_document;
end $$;

create or replace function edu_docs.restore_from_trash(p_document uuid)
returns void language plpgsql security definer set search_path='' as $$
begin
 if not edu_docs.can_manage_document(p_document) then raise exception 'Accès refusé' using errcode='42501'; end if;
 update public.edu_documents set status='active',deleted_at=null,deleted_by=null,purge_after=null,
  archived_at=null,updated_at=now(),updated_by=(select auth.uid())
 where id=p_document and status='deleted' and (purge_after is null or purge_after>now());
 if not found then raise exception 'Document introuvable ou délai de restauration expiré'; end if;
 insert into public.edu_document_events(document_id,school_id,actor_id,event_type)
 select id,school_id,(select auth.uid()),'restored' from public.edu_documents where id=p_document;
end $$;

create or replace function edu_docs.list_trash(p_school text)
returns table(id uuid,title text,scope text,deleted_at timestamptz,purge_after timestamptz)
language sql stable security definer set search_path='' as $$
 select d.id,d.title,d.scope,d.deleted_at,d.purge_after
 from public.edu_documents d
 where d.school_id=p_school and d.status='deleted'
 and edu_docs.is_member(p_school,array['direction'])
 order by d.deleted_at desc
$$;

revoke all on function edu_docs.add_document_version(uuid,text,text,text,bigint,text) from public,anon;
revoke all on function edu_docs.move_to_trash(uuid,integer) from public,anon;
revoke all on function edu_docs.restore_from_trash(uuid) from public,anon;
revoke all on function edu_docs.list_trash(text) from public,anon;
grant execute on function edu_docs.add_document_version(uuid,text,text,text,bigint,text) to authenticated;
grant execute on function edu_docs.move_to_trash(uuid,integer) to authenticated;
grant execute on function edu_docs.restore_from_trash(uuid) to authenticated;
grant execute on function edu_docs.list_trash(text) to authenticated;
commit;
