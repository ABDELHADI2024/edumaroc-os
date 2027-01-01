begin;
create schema if not exists edu_docs;
revoke all on schema edu_docs from public, anon, authenticated;
grant usage on schema edu_docs to authenticated;

create table if not exists public.edu_doc_memberships (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 school_id text not null,
 site_id text,
 role text not null check (role in ('direction','secretariat','teacher','student_life','parent','student','saas_support')),
 active boolean not null default true,
 created_at timestamptz not null default now(),
 unique(user_id,school_id,site_id,role)
);
create index if not exists edu_doc_memberships_user_idx on public.edu_doc_memberships(user_id,school_id) where active;

create table if not exists public.edu_doc_student_links (
 id uuid primary key default gen_random_uuid(),
 school_id text not null,
 student_ref text not null,
 user_id uuid not null references auth.users(id) on delete cascade,
 relationship text not null default 'parent',
 active boolean not null default true,
 created_at timestamptz not null default now(),
 unique(school_id,student_ref,user_id,relationship)
);
create index if not exists edu_doc_student_links_user_idx on public.edu_doc_student_links(user_id,school_id,student_ref) where active;

create table if not exists public.edu_doc_categories (
 id uuid primary key default gen_random_uuid(),
 school_id text not null,
 scope text not null check(scope in ('student','school')),
 code text not null,
 label text not null,
 confidential boolean not null default false,
 active boolean not null default true,
 created_at timestamptz not null default now(),
 unique(school_id,scope,code)
);

create table if not exists public.edu_documents (
 id uuid primary key default gen_random_uuid(),
 school_id text not null,
 site_id text,
 scope text not null check(scope in ('student','school')),
 student_ref text,
 category_id uuid references public.edu_doc_categories(id),
 title text not null check(length(trim(title)) between 1 and 200),
 description text,
 document_date date,
 status text not null default 'draft' check(status in ('draft','pending','published','active','archived','deleted')),
 confidentiality text not null default 'internal' check(confidentiality in ('internal','restricted','medical')),
 retention_until date,
 current_version_id uuid,
 created_by uuid not null default auth.uid() references auth.users(id),
 updated_by uuid not null default auth.uid() references auth.users(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 archived_at timestamptz,
 deleted_at timestamptz,
 constraint edu_documents_scope_student check ((scope='student' and student_ref is not null) or (scope='school' and student_ref is null))
);
create index if not exists edu_documents_school_scope_idx on public.edu_documents(school_id,scope,status,created_at desc);
create index if not exists edu_documents_student_idx on public.edu_documents(school_id,student_ref,created_at desc) where student_ref is not null;
create index if not exists edu_documents_search_idx on public.edu_documents using gin (to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(description,'')));

create table if not exists public.edu_document_versions (
 id uuid primary key default gen_random_uuid(),
 document_id uuid not null references public.edu_documents(id) on delete restrict,
 school_id text not null,
 storage_path text not null unique,
 original_name text not null,
 mime_type text not null check(mime_type in ('application/pdf','image/jpeg','image/png')),
 size_bytes bigint not null check(size_bytes between 1 and 15728640),
 sha256 text,
 uploaded_by uuid not null default auth.uid() references auth.users(id),
 created_at timestamptz not null default now(),
 version_no integer not null check(version_no > 0),
 unique(document_id,version_no)
);
alter table public.edu_documents drop constraint if exists edu_documents_current_version_fk;
alter table public.edu_documents add constraint edu_documents_current_version_fk foreign key(current_version_id) references public.edu_document_versions(id) on delete set null;

create table if not exists public.edu_document_events (
 id bigint generated always as identity primary key,
 document_id uuid not null references public.edu_documents(id) on delete restrict,
 school_id text not null,
 actor_id uuid not null default auth.uid() references auth.users(id),
 event_type text not null check(event_type in ('created','uploaded','viewed','downloaded','published','archived','restored','deleted','version_added','metadata_updated')),
 details jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);
create index if not exists edu_document_events_doc_idx on public.edu_document_events(document_id,created_at desc);

create or replace function edu_docs.is_member(p_school text, p_roles text[] default null)
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.edu_doc_memberships m
 where m.user_id=(select auth.uid()) and m.school_id=p_school and m.active
 and (p_roles is null or m.role=any(p_roles)))
$$;
create or replace function edu_docs.can_access_student(p_school text,p_student text)
returns boolean language sql stable security definer set search_path = '' as $$
 select edu_docs.is_member(p_school,array['direction','secretariat','teacher','student_life','saas_support'])
 or exists(select 1 from public.edu_doc_student_links l where l.user_id=(select auth.uid())
 and l.school_id=p_school and l.student_ref=p_student and l.active)
 or exists(select 1 from public.edu_doc_memberships m where m.user_id=(select auth.uid())
 and m.school_id=p_school and m.active and m.role='student' and m.site_id is not null
 and m.site_id=p_student)
$$;
create or replace function edu_docs.can_read_document(p_document uuid)
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.edu_documents d
 where d.id=p_document and d.status not in ('deleted')
 and edu_docs.is_member(d.school_id,array['direction','secretariat','teacher','student_life','parent','student','saas_support'])
 and (d.scope='school'
   and edu_docs.is_member(d.school_id,array['direction','secretariat','teacher','student_life','saas_support'])
   or d.scope='student' and edu_docs.can_access_student(d.school_id,d.student_ref)
      and (d.confidentiality<>'medical' or edu_docs.is_member(d.school_id,array['direction','secretariat','student_life']))))
$$;
create or replace function edu_docs.can_manage_document(p_document uuid)
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.edu_documents d
 where d.id=p_document and edu_docs.is_member(d.school_id,array['direction','secretariat','student_life'])
 and (d.scope='school' or d.scope='student'))
$$;

alter table public.edu_doc_memberships enable row level security;
alter table public.edu_doc_student_links enable row level security;
alter table public.edu_doc_categories enable row level security;
alter table public.edu_documents enable row level security;
alter table public.edu_document_versions enable row level security;
alter table public.edu_document_events enable row level security;

drop policy if exists edu_doc_memberships_self_read on public.edu_doc_memberships;
create policy edu_doc_memberships_self_read on public.edu_doc_memberships for select to authenticated using(user_id=(select auth.uid()));
drop policy if exists edu_doc_links_self_read on public.edu_doc_student_links;
create policy edu_doc_links_self_read on public.edu_doc_student_links for select to authenticated using(user_id=(select auth.uid()) or edu_docs.is_member(school_id,array['direction','secretariat']));
drop policy if exists edu_doc_categories_read on public.edu_doc_categories;
create policy edu_doc_categories_read on public.edu_doc_categories for select to authenticated using(edu_docs.is_member(school_id,array['direction','secretariat','teacher','student_life','parent','student']));
drop policy if exists edu_doc_categories_manage on public.edu_doc_categories;
create policy edu_doc_categories_manage on public.edu_doc_categories for all to authenticated using(edu_docs.is_member(school_id,array['direction'])) with check(edu_docs.is_member(school_id,array['direction']));

drop policy if exists edu_documents_read on public.edu_documents;
create policy edu_documents_read on public.edu_documents for select to authenticated using (
 status<>'deleted' and (
  (scope='school' and edu_docs.is_member(school_id,array['direction','secretariat','teacher','student_life']))
  or (scope='student' and edu_docs.can_access_student(school_id,student_ref)
      and (confidentiality<>'medical' or edu_docs.is_member(school_id,array['direction','secretariat','student_life'])))
  or (status='published' and scope='student' and edu_docs.can_access_student(school_id,student_ref))
 ));
drop policy if exists edu_documents_insert on public.edu_documents;
create policy edu_documents_insert on public.edu_documents for insert to authenticated with check (
 created_by=(select auth.uid()) and edu_docs.is_member(school_id,array['direction','secretariat','student_life'])
);
drop policy if exists edu_documents_update on public.edu_documents;
create policy edu_documents_update on public.edu_documents for update to authenticated using(edu_docs.is_member(school_id,array['direction','secretariat','student_life'])) with check(edu_docs.is_member(school_id,array['direction','secretariat','student_life']));
drop policy if exists edu_documents_delete on public.edu_documents;
create policy edu_documents_delete on public.edu_documents for delete to authenticated using(edu_docs.is_member(school_id,array['direction']));

drop policy if exists edu_versions_read on public.edu_document_versions;
create policy edu_versions_read on public.edu_document_versions for select to authenticated using(edu_docs.can_read_document(document_id));
drop policy if exists edu_versions_insert on public.edu_document_versions;
create policy edu_versions_insert on public.edu_document_versions for insert to authenticated with check(edu_docs.can_manage_document(document_id) and uploaded_by=(select auth.uid()));
drop policy if exists edu_events_read on public.edu_document_events;
create policy edu_events_read on public.edu_document_events for select to authenticated using(edu_docs.is_member(school_id,array['direction','secretariat','student_life']));
drop policy if exists edu_events_insert on public.edu_document_events;
create policy edu_events_insert on public.edu_document_events for insert to authenticated with check(actor_id=(select auth.uid()) and edu_docs.is_member(school_id,array['direction','secretariat','student_life']));

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('edu-documents','edu-documents',false,15728640,array['application/pdf','image/jpeg','image/png'])
on conflict(id) do update set public=false,file_size_limit=15728640,allowed_mime_types=array['application/pdf','image/jpeg','image/png'];

drop policy if exists edu_documents_storage_select on storage.objects;
create policy edu_documents_storage_select on storage.objects for select to authenticated using(
 bucket_id='edu-documents' and exists(
  select 1 from public.edu_document_versions v
  where v.storage_path=name and edu_docs.can_read_document(v.document_id)
 ));
drop policy if exists edu_documents_storage_insert on storage.objects;
create policy edu_documents_storage_insert on storage.objects for insert to authenticated with check(
 bucket_id='edu-documents' and exists(
  select 1 from public.edu_document_versions v
  where v.storage_path=name and edu_docs.can_manage_document(v.document_id)
  and v.uploaded_by=(select auth.uid())
 ));
drop policy if exists edu_documents_storage_delete on storage.objects;
create policy edu_documents_storage_delete on storage.objects for delete to authenticated using(
 bucket_id='edu-documents' and exists(
  select 1 from public.edu_document_versions v
  where v.storage_path=name and edu_docs.is_member(v.school_id,array['direction'])
 ));
commit;
