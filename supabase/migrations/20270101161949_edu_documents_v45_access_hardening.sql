begin;
-- Parents and students can only read published individual documents.
drop policy if exists edu_documents_read on public.edu_documents;
create policy edu_documents_read on public.edu_documents for select to authenticated using (
 status <> 'deleted' and (
  (scope='school' and status in ('published','active','archived')
   and edu_docs.is_member(school_id,array['direction','secretariat','teacher','student_life']))
  or
  (scope='student' and edu_docs.can_access_student(school_id,student_ref)
   and (confidentiality <> 'medical' or edu_docs.is_member(school_id,array['direction','secretariat','student_life']))
   and (
    edu_docs.is_member(school_id,array['direction','secretariat','student_life'])
    or status='published'
   ))
 )
);

-- Upload is allowed only under <school_id>/<document_uuid>/<version_uuid> and only for an authorized document manager.
drop policy if exists edu_documents_storage_insert on storage.objects;
create policy edu_documents_storage_insert on storage.objects for insert to authenticated with check (
 bucket_id='edu-documents'
 and array_length(string_to_array(name,'/'),1)=3
 and exists (
  select 1 from public.edu_documents d
  where d.id::text=split_part(name,'/',2)
    and d.school_id=split_part(name,'/',1)
    and edu_docs.is_member(d.school_id,array['direction','secretariat','student_life'])
 )
);
-- Storage paths are immutable; updates are not permitted from clients.
drop policy if exists edu_documents_storage_update on storage.objects;
create policy edu_documents_storage_update on storage.objects for update to authenticated using(false) with check(false);

-- Keep category defaults generic and non-sensitive; schools may customize after onboarding.
insert into public.edu_doc_categories(school_id,scope,code,label,confidential)
select s.school_id, c.scope, c.code, c.label, c.confidential
from (select distinct school_id from public.edu_doc_memberships) s
cross join (values
 ('student','admission','Inscription et admission',false),
 ('student','identity','Identité de l’élève',true),
 ('student','certificate','Certificats et attestations',false),
 ('student','report','Bulletins et relevés',false),
 ('student','absence','Justificatifs d’absence',true),
 ('student','health','Santé et urgences',true),
 ('student','transfer','Transfert et radiation',true),
 ('school','governance','Direction et gouvernance',true),
 ('school','admin','Administration et secrétariat',false),
 ('school','finance','Finance et comptabilité',true),
 ('school','hr','Ressources humaines',true),
 ('school','pedagogy','Pédagogie',false),
 ('school','contracts','Contrats et fournisseurs',true),
 ('school','circular','Circulaires et communications',false),
 ('school','procedure','Procédures et règlements',false),
 ('school','audit','Rapports et audits',true)
) as c(scope,code,label,confidential)
on conflict(school_id,scope,code) do nothing;
commit;
