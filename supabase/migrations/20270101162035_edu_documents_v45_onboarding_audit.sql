begin;
create or replace function edu_docs.can_read_document(p_document uuid)
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.edu_documents d
 left join public.edu_doc_categories c on c.id=d.category_id
 where d.id=p_document and d.status not in ('deleted')
 and (
  (d.scope='school' and d.status in ('published','active','archived') and (
    edu_docs.is_member(d.school_id,array['direction','secretariat','student_life','saas_support'])
    or (c.code='pedagogy' and edu_docs.is_member(d.school_id,array['teacher']))
  ))
  or (d.scope='student' and edu_docs.can_access_student(d.school_id,d.student_ref)
    and (d.confidentiality<>'medical' or edu_docs.is_member(d.school_id,array['direction','secretariat','student_life']))
    and (edu_docs.is_member(d.school_id,array['direction','secretariat','student_life','saas_support']) or d.status='published'))
 )
)
$$;
drop policy if exists edu_doc_memberships_direction_manage on public.edu_doc_memberships;
create policy edu_doc_memberships_direction_manage on public.edu_doc_memberships for all to authenticated
using(edu_docs.is_member(school_id,array['direction']))
with check(edu_docs.is_member(school_id,array['direction']));
drop policy if exists edu_doc_links_direction_manage on public.edu_doc_student_links;
create policy edu_doc_links_direction_manage on public.edu_doc_student_links for all to authenticated
using(edu_docs.is_member(school_id,array['direction','secretariat']))
with check(edu_docs.is_member(school_id,array['direction','secretariat']));
drop policy if exists edu_versions_insert on public.edu_document_versions;
create policy edu_versions_insert on public.edu_document_versions for insert to authenticated with check(
 uploaded_by=(select auth.uid()) and exists(
  select 1 from public.edu_documents d where d.id=document_id and d.school_id=edu_document_versions.school_id
   and edu_docs.can_manage_document(d.id)
 )
);
commit;
