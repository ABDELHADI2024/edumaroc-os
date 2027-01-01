begin;
do $$
declare r jsonb;k bigint;m bigint;n bigint;d bigint;x jsonb;
begin
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 r:=public.edu_options('role','{"nom":"Validation test","droits":["traiter"]}');
 select id into strict k from edu_demo.roles_site where site='agdal' and nom='Validation test';
 perform public.edu_options('attribuer',jsonb_build_object('role',k,'profil','agdal-surveillance'));
 x:=jsonb_build_object('nom','Demande essai','champs','[{"type":"texte","requis":true,"nom":"Objet"},{"type":"liste","choix":["A","B"],"nom":"Groupe"}]'::jsonb,'etapes',jsonb_build_array(jsonb_build_object('nom','Examen','role',k),jsonb_build_object('nom','Décision','role',k)));
 perform public.edu_options('modele',x);
 select id into strict m from edu_demo.procedures_site where site='agdal' and nom='Demande essai';
 select identite into strict n from edu_demo.parcours41 where parent='agdal-parent' and sortie is null limit 1;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-parent'),true);
 r:=public.edu_demandes('envoyer',jsonb_build_object('modele',m,'eleve',n,'reponses',jsonb_build_array('Test','A')));
 select id into strict d from edu_demo.demandes_site where modele=m;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 perform public.edu_options('modele',x);
 assert not (select actif from edu_demo.procedures_site where id=m);
 perform public.edu_options('publier',jsonb_build_object('id',m,'actif',true));
 perform public.edu_options('module','{"code":"assiduite","actif":false}');
 assert public.edu_assiduite()->'modules'->>'assiduite'='false';
 begin
  perform public.edu_options('module','{"code":"eleves","actif":false}');
  raise exception 'dépendance ignorée';
 exception when raise_exception then if sqlerrm not like 'Module indispensable%' then raise;end if;end;
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='sale-direction'),true);
 assert public.edu_assiduite()->'modules'->>'assiduite'='true';
 assert not exists(select 1 from jsonb_array_elements(public.edu_demandes()->'rows') where value->>'id'=d::text);
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-surveillance'),true);
 perform public.edu_demandes('valider',jsonb_build_object('id',d,'version',1,'motif','Vérifié'));
 perform public.edu_demandes('valider',jsonb_build_object('id',d,'version',2,'motif','Accord'));
 assert (select etat='validée' and modele=m from edu_demo.demandes_site where id=d);
end;$$;
select 'Socle OK' as bilan;
rollback;
