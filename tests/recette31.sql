-- Fixtures de développement uniquement. Transaction annulée après les contrôles.
begin;
do $$
declare r jsonb; x jsonb:=jsonb_build_object('enfant','Recette sans conservation','tel','0600000000','tuteur','Exemple','naissance','2016-05-06','niveau','CM1'); n bigint; d jsonb;
begin
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 r:=public.edu_inscription('config','{"agent":"agdal-surveillance","champs":["Langue"],"pieces":["Extrait"]}');
 assert r->>'delegue'='agdal-surveillance';
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-surveillance'),true);
 r:=public.edu_inscription('import',jsonb_build_object('rows',jsonb_build_array(x)));
 assert (r->>'agent')::boolean and not (r->>'admin')::boolean;
 select value into strict d from jsonb_array_elements(r->'rows') where value->>'enfant'=x->>'enfant';
 assert d->'pieces'='["Extrait"]'::jsonb and d->'champs'='["Langue"]'::jsonb;
 begin
  perform public.edu_inscription('verifie',d);
  raise exception 'Contrôle manquant';
 exception when raise_exception then if sqlerrm not like 'Pièces obligatoires%' then raise;end if;end;
 perform public.edu_inscription('complement',d||'{"motif":"Pièce demandée"}');
 begin
  perform public.edu_inscription('import',jsonb_build_object('rows',jsonb_build_array(x)));
  raise exception 'Doublon accepté';
 exception when raise_exception then if sqlerrm not like 'Doublon détecté%' then raise;end if;end;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-parent'),true);
 r:=public.edu_inscription('brouillon',jsonb_build_object('fiche',x));
 select (value->>'id')::bigint into strict n from jsonb_array_elements(r->'rows') where value->>'enfant'=x->>'enfant';
 r:=public.edu_inscription('brouillon',jsonb_build_object('fiche',x||'{"enfant":"Fratrie fictive"}','frere',n));
 assert (select count(*) from edu_demo.candidatures where famille=(select famille from edu_demo.candidatures where id=n))=2;
end;$$;
select 'Délégation, import, pièces, complément, doublon et fratrie OK' as controles;
rollback;
