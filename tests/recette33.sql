begin;
do $$
declare x jsonb:='{"enfant":"Test complet","naissance":"2017-01-01","pere":"Test","tel":"0600000000","niveau":"QA33"}';n bigint;q bigint;r jsonb;b jsonb;
begin
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 perform public.edu_inscription('config','{"agent":"","pieces":[],"champs":[]}');
 perform public.edu_inscription('charte','{"couleur":"#123456","logo":"","prefixe":"QA","largeur":6,"prochain":9000}');
 perform public.edu_inscription('classe','{"nom":"A","niveau":"QA33","capacite":1,"annee":"2027/2028"}');
 n:=edu_demo.creer('agdal','agdal-parent',x,'admis');
 b:=jsonb_build_object('id',n,'version',1);
 perform public.edu_inscription('tarif',b||'{"frais":300,"minimum":150,"conditions":"TEST"}');
 perform public.edu_inscription('derogation',b||'{"motif":"Report","minimum":0}');
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-parent'),true);
 b:=b||'{"version":2,"accord":"oui","signataire":"Parent test","frais":300,"minimum":0,"conditions":"TEST"}';
 perform public.edu_inscription('signer',b);
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 perform public.edu_inscription('contresigner',b||'{"version":3,"signataire":"Direction test"}');
 begin
  perform public.edu_inscription('tarif',b||'{"version":4,"frais":500}');
  raise exception 'modification inattendue';
 exception when raise_exception then if sqlerrm not like 'Retirez%' then raise;end if;end;
 perform public.edu_inscription('inscrit',b||'{"version":4}');
 assert exists(select 1 from edu_demo.cycle32 where dossier=n and accord->>'direction'='Direction test' and matricule='QA-009000');
 perform public.edu_inscription('versement',b||'{"version":5,"reference":"V33","montant":100}');
 perform public.edu_inscription('abandon',b||'{"version":5,"motif":"Arrêt"}');
 assert exists(select 1 from edu_demo.cycle32 where dossier=n and fermeture='abandon' and sortie is not null and verse=100);
 q:=edu_demo.creer('agdal',null,x||'{"enfant":"Annulation"}','admis');
 perform public.edu_inscription('inscrit',jsonb_build_object('id',q,'version',1));
 perform public.edu_inscription('annulation',jsonb_build_object('id',q,'version',2,'motif','Erreur'));
 assert (select fermeture='annulation' from edu_demo.cycle32 where dossier=q);
 q:=edu_demo.creer('agdal','agdal-parent',x||'{"enfant":"Retrait"}','envoye');
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-parent'),true);
 r:=public.edu_inscription('desistement',jsonb_build_object('id',q,'version',1,'motif','Retrait'));
 assert (select fermeture='desistement' from edu_demo.cycle32 where dossier=q);
 assert (select count(*) from edu_demo.evenements33 where dossier=n)>=7;
 assert r->'historique'='null'::jsonb;
end;$$;
select 'V33 OK' as resultat;
rollback;
