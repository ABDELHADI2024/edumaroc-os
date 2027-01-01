-- Données exclusivement fictives, transaction entièrement annulée.
begin;
do $$
declare n bigint; n2 bigint;enf bigint; titular bigint; ext bigint; autre bigint; invite uuid;
 r jsonb;b jsonb;v jsonb; h jsonb; x jsonb:='{"enfant":"Enfant recette","pere":"Test","tel":"0600000000","naissance":"2016-06-04","niveau":"QA42F"}';
begin
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 perform public.edu_inscription('config','{"agent":"agdal-surveillance","pieces":[],"champs":[]}');
 perform public.edu_inscription('classe','{"nom":"A","niveau":"QA42F","capacite":5,"annee":"2027/2028"}');
 n:=edu_demo.creer('agdal','agdal-parent',x,'admis');
 perform public.edu_inscription('inscrit',jsonb_build_object('id',n,'version',1));
 select identite into strict enf from edu_demo.parcours41 where dossier=n;
 select id into strict titular from edu_demo.liens42 where enfant=enf;
 b:=jsonb_build_object('enfant',enf,'motif','Recette de développement');
 r:=public.edu_famille('situation',b||'{"version":1,"situation":"Parents séparés","consigne":"Appeler le secrétariat","blocage":false}');
 r:=public.edu_famille('ajouter',b||'{"version":2,"nom":"Tante exemple","relation":"Tante","urgence":1,"tel":"0611111111","droits":["sortie"]}');
 select id into strict autre from edu_demo.liens42 where enfant=enf and urgence=1;
 r:=public.edu_famille('ajouter',b||'{"version":3,"nom":"Payeur test","relation":"Responsable financier","email":"parent.sale@example.invalid","droits":["finance"]}');
 select id into strict ext from edu_demo.liens42 where enfant=enf and droits=array['finance'];
 r:=public.edu_famille('inviter',b||jsonb_build_object('version',4,'lien',ext));
 invite:=(r->>'cle')::uuid;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='sale-parent'),true);
 perform public.edu_famille('lier',jsonb_build_object('code',invite));
 select value into strict h from jsonb_array_elements(public.edu_famille()->'rows') where value->>'id'=enf::text;
 assert h?'frais' and not h?'classe' and not h?'docs' and not h?'consigne' and not h?'liens';
 assert not exists(select 1 from edu_demo.invitations42 where code=invite);
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='sale-direction'),true);
 perform public.edu_inscription('config','{"agent":"","pieces":[],"champs":[]}');
 perform public.edu_inscription('classe','{"nom":"B","niveau":"QA42F","capacite":5,"annee":"2027/2028"}');
 n2:=edu_demo.creer('sale','sale-parent',x||'{"enfant":"Autre enfant"}','admis');
 perform public.edu_inscription('inscrit',jsonb_build_object('id',n2,'version',1));
 assert not exists(select 1 from jsonb_array_elements(public.edu_famille()->'rows') where value->>'id'=enf::text);
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='sale-parent'),true);
 assert (select count(distinct value->>'ecole') from jsonb_array_elements(public.edu_famille()->'rows'))=2;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-surveillance'),true);
 perform public.edu_famille('appel',b||jsonb_build_object('version',5,'lien',autre));
 perform public.edu_famille('alerte',b||'{"version":6}');
 begin
  perform public.edu_famille('remise',b||jsonb_build_object('version',7,'lien',autre,'controle','oui'));
  raise exception 'blocage absent';
 exception when raise_exception then if sqlerrm not like 'Remise bloquée%' then raise;end if;end;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 perform public.edu_famille('situation',b||'{"version":7,"situation":"Parents divorcés","blocage":false}');
 perform public.edu_famille('modifier',b||jsonb_build_object('version',8,'lien',autre,'nom','Tante exemple','tel','0611111111','relation','Tante','urgence',2,'droits',array['sortie'],'fin',current_date-2));
 begin
  perform public.edu_famille('remise',b||jsonb_build_object('version',9,'lien',autre,'controle','oui'));
  raise exception 'date ignorée';
 exception when raise_exception then if sqlerrm not like 'Remise bloquée%' then raise;end if;end;
 perform public.edu_famille('modifier',b||jsonb_build_object('version',9,'lien',autre,'nom','Tante exemple','tel','0611111111','relation','Tante','urgence',2,'droits',array['sortie'],'fin',current_date+2));
 perform public.edu_famille('remise',b||jsonb_build_object('version',10,'lien',autre,'controle','oui'));
 begin
  perform public.edu_famille('remise',b||jsonb_build_object('version',11,'lien',autre,'controle','oui'));
  raise exception 'doublon ignoré';
 exception when raise_exception then if sqlerrm not like 'Sortie déjà%' then raise;end if;end;
 perform public.edu_famille('suspendre',b||jsonb_build_object('version',11,'lien',titular));
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-parent'),true);
 assert not exists(select 1 from jsonb_array_elements(public.edu_referentiel()->'rows') where value->>'id'=enf::text);
 assert not exists(select 1 from jsonb_array_elements(public.edu_inscription()->'rows') where value->>'id'=n::text);
 assert not exists(select 1 from jsonb_array_elements(public.edu_famille()->'rows') where value->>'id'=enf::text);
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 perform public.edu_famille('retablir',b||jsonb_build_object('version',12,'lien',titular));
 assert (select count(*) from edu_demo.actions42 where enfant=enf)=13;
end;$$;
select 'V4.2 OK' as bilan;
rollback;
