begin;
create or replace function edu_docs.can_access_student(p_school text,p_student text)
returns boolean language sql stable security definer set search_path = '' as $$
 select edu_docs.is_member(p_school,array['direction','secretariat','student_life','saas_support'])
 or exists(select 1 from public.edu_doc_student_links l
  where l.user_id=(select auth.uid()) and l.school_id=p_school and l.student_ref=p_student and l.active
   and ((l.relationship='parent' and exists(select 1 from public.edu_doc_memberships m where m.user_id=(select auth.uid()) and m.school_id=p_school and m.role='parent' and m.active))
     or (l.relationship='student' and exists(select 1 from public.edu_doc_memberships m where m.user_id=(select auth.uid()) and m.school_id=p_school and m.role='student' and m.active))
     or (l.relationship='teacher' and exists(select 1 from public.edu_doc_memberships m where m.user_id=(select auth.uid()) and m.school_id=p_school and m.role='teacher' and m.active)))
 )
$$;
create or replace function edu_docs.can_read_document(p_document uuid)
returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.edu_documents d
 left join public.edu_doc_categories c on c.id=d.category_id
 where d.id=p_document and d.status not in ('deleted')
 and (
  (d.scope='school' and (
    edu_docs.is_member(d.school_id,array['direction','secretariat','student_life','saas_support'])
    or (c.code='pedagogy' and edu_docs.is_member(d.school_id,array['teacher']))
  ))
  or (d.scope='student' and edu_docs.can_access_student(d.school_id,d.student_ref)
    and (d.confidentiality<>'medical' or edu_docs.is_member(d.school_id,array['direction','secretariat','student_life'])))
 )
)
$$;
drop policy if exists edu_documents_read on public.edu_documents;
create policy edu_documents_read on public.edu_documents for select to authenticated using (
 status <> 'deleted' and (
  (scope='school' and status in ('published','active','archived') and (
    edu_docs.is_member(school_id,array['direction','secretariat','student_life','saas_support'])
    or (exists(select 1 from public.edu_doc_categories c where c.id=category_id and c.code='pedagogy')
      and edu_docs.is_member(school_id,array['teacher']))
  ))
  or (scope='student' and edu_docs.can_access_student(school_id,student_ref)
   and (confidentiality <> 'medical' or edu_docs.is_member(school_id,array['direction','secretariat','student_life']))
   and (edu_docs.is_member(school_id,array['direction','secretariat','student_life','saas_support']) or status='published')
  )
 )
);
commit;
