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
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 r:=public.edu_inscription('config','{"agent":"","champs":["Sport"],"pieces":[]}');
 assert r->>'delegue' is null;
 r:=public.edu_inscription('import',jsonb_build_object('rows',jsonb_build_array(x||'{"enfant":"Test rentrée","extra0":"Tennis"}')));
 select value into strict d from jsonb_array_elements(r->'rows') where value->>'enfant'='Test rentrée';
 n:=(d->>'id')::bigint;
 perform public.edu_inscription('classe','{"annee":"2027/2028","niveau":"CM1","nom":"Recette","capacite":2}');
 perform public.edu_inscription('verifie',jsonb_build_object('id',n,'version',1));
 perform public.edu_inscription('admis',jsonb_build_object('id',n,'version',2));
 perform public.edu_inscription('inscrit',jsonb_build_object('id',n,'version',3));
 perform public.edu_inscription('renouveler',jsonb_build_object('id',n,'version',4,'niveau','CM2'));
 assert exists(select 1 from edu_demo.candidatures where origine=n and annee='2028/2029' and not fiche?'extra0' and fiche->>'tel'='0600000000');
end;$$;
select 'Délégation, import, pièces, complément, doublon et fratrie OK' as controles;
rollback;
