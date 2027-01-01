begin;
select set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
set local role authenticated;
do $$ begin
 assert not has_table_privilege('authenticated','public.edu_documents','UPDATE');
 assert not has_function_privilege('anon','public.edu_dossiers(text,text,jsonb)','EXECUTE');
 assert not has_schema_privilege('authenticated','edu_docs','USAGE');
 assert public.edu_alerte46() ? 'dernier';
 assert exists(select from storage.objects where bucket_id='edu-documents' and name like 'agdal/%');
end;$$;
reset role;
select set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='sale-direction'),true);
set local role authenticated;
do $$ begin
 assert not exists(select from storage.objects where bucket_id='edu-documents' and name like 'agdal/%');
 assert not exists(select from jsonb_array_elements(public.edu_dossiers('docs')->'rows') a where a->>'nom'='Lina Amrani');
end;$$;
reset role;
select set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-enseignant'),true);
set local role authenticated;
do $$ begin
 assert not exists(select from storage.objects where bucket_id='edu-documents');
 begin perform public.edu_dossiers('docs');assert false;exception when raise_exception then null;end;
end;$$;
select 'RLS OK' bilan;
rollback;
