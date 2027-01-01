-- Environnement de démonstration Agdal uniquement. Crée une fiche fictive distincte.
begin;
do $$
declare n bigint;ident bigint; lien_id bigint; k bigint;r jsonb;
begin
 perform set_config('request.jwt.claim.sub',(select auth_id::text from edu_demo.profils where id='agdal-direction'),true);
 if exists(select 1 from edu_demo.candidatures where site='agdal' and enfant='Inès Démo Santé') then return;end if;
 n:=edu_demo.creer('agdal','agdal-parent','{"enfant":"Inès Démo Santé","niveau":"6e","naissance":"2016-04-10","tel":"0600000000","tuteur":"Responsable fictif"}','inscrit');
 update edu_demo.cycle32 set confirmation=now(),matricule='TEST',classe=(select id from edu_demo.classes32 where site='agdal' and niveau='6e' and nom='6e A' and annee='2027/2028') where dossier=n;
 select identite into strict ident from edu_demo.parcours41 where dossier=n;
 update edu_demo.liens42 set droits=array_append(droits,'legal'),relation='Tuteur fictif' where enfant=ident returning id into lien_id;
 perform public.edu_sante('autoriser',jsonb_build_object('enfant',ident,'lien',lien_id));
 perform public.edu_famille('ajouter',jsonb_build_object('enfant',ident,'version',1,'nom','Contact démonstration','relation','Proche','urgence',1,'tel','0000000000','motif','Exemple sans appel réel','droits','[]'::jsonb));
 perform public.edu_options('role','{"nom":"Référent de démonstration","droits":["traiter","sante_lire","sante_evenement","urgence"]}');
 select id into strict k from edu_demo.roles_site where nom='Référent de démonstration' and site='agdal';
 perform public.edu_options('attribuer',jsonb_build_object('role',k,'profil','agdal-surveillance'));
 perform public.edu_options('modele',jsonb_build_object('nom','Demande de document','champs','[{"nom":"Document","type":"liste","requis":true,"choix":["Attestation","Duplicata"]},{"nom":"Précisions","type":"texte","requis":false}]'::jsonb,'etapes',jsonb_build_array(jsonb_build_object('nom','À vérifier','role',k))));
end;$$;
select 'Démonstration OK' as bilan;
commit;
