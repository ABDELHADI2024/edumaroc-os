create or replace function public.edu_sante(op text default 'lire',payload jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; droits text[];est_admin boolean;est_parent boolean;est_medical boolean;est_incident boolean;est_urgence boolean;
 ident bigint:=(payload->>'enfant')::bigint;personne bigint:=(payload->>'lien')::bigint;ref bigint;fiche jsonb;contacts jsonb;historique jsonb;
 jour date:=timezone('Africa/Casablanca',now())::date; objet text:=btrim(payload->>'objet'); choix text:=payload->>'choix';fin date; precedent edu_demo.decisions44%rowtype; identite edu_demo.identites41%rowtype;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if not edu_demo.actif(p.site,'sante') then raise exception 'Santé non activée pour ce site';end if;
 droits:=edu_demo.autorisations(p.id,p.site);
 est_admin:=p.fonction='direction';est_parent:=p.fonction='parent';est_medical:='sante_lire'=any(droits);est_incident:='sante_evenement'=any(droits);est_urgence:='urgence'=any(droits);
 if not (est_admin or est_parent or est_medical or est_incident or est_urgence) then raise exception 'Aucune habilitation santé';end if;
 if length(payload::text)>5500 then raise exception 'Réduisez la longueur des renseignements';end if;
 if ident is not null then
  select * into identite from edu_demo.identites41 i where i.id=ident and not archive and site=p.site and
   (select u.sortie is null from edu_demo.parcours41 u where u.identite=i.id order by u.annee desc limit 1) for update;
  if identite.id is null then raise exception 'Fiche indisponible';end if;
  if est_parent then
   select l.id into personne from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte join edu_demo.habilitations44 h on h.lien=l.id
   where a.profil=p.id and l.enfant=ident and edu_demo.actif42(l) and 'legal'=any(l.droits) for update of l;
   if personne is null then raise exception 'Habilitation parentale requise';end if;
  end if;
 elsif op is distinct from 'lire' then raise exception 'Sélectionnez un élève';end if;
 if op in ('autoriser','revoquer') and est_admin then
  perform 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte where l.id=personne and l.enfant=ident and
   (op='revoquer' or (edu_demo.actif42(l) and 'legal'=any(l.droits) and a.profil is not null and exists(select 1 from edu_demo.profils where id=a.profil and site=p.site))) for update of l;
  if not found then raise exception 'Responsable légal actif et compte du site requis';end if;
  if op='autoriser' then insert into edu_demo.habilitations44(lien,acteur) values(personne,p.id) on conflict do nothing;
  else delete from edu_demo.habilitations44 where lien=personne;end if;ref:=personne;
 elsif op='declarer' and est_parent then
  if (select max(id) from edu_demo.declarations44 where lien=personne) is distinct from (payload->>'precedent')::bigint then raise exception 'Déclaration modifiée. Actualisez.';end if;
  if nullif(btrim(payload->>'allergies'),'') is null or nullif(btrim(payload->>'traitements'),'') is null or nullif(btrim(payload->>'precautions'),'') is null then raise exception 'Renseignez les trois rubriques, même si aucune information n’est disponible';end if;
  insert into edu_demo.declarations44(lien,auteur,allergies,traitements,precautions) values(personne,p.id,payload->>'allergies',payload->>'traitements',payload->>'precautions') returning id into ref;
 elsif op='decision' and est_parent then
  if coalesce(length(objet),0) not between 3 and 200 or coalesce(choix,'') not in ('accord','refus','retrait') then raise exception 'Objet et décision obligatoires';end if;
  select z.* into precedent from edu_demo.decisions44 z where z.lien=personne and lower(z.objet)=lower(btrim(payload->>'objet')) order by id desc limit 1;
  if choix='retrait' then
   if precedent.id is null or precedent.choix<>'accord' or precedent.id is distinct from (payload->>'precedent')::bigint then raise exception 'Accord déjà modifié';end if;fin:=jour;
  else
   fin:=(payload->>'fin')::date;
   if fin is null or fin not between jour and jour+366 or payload->>'confirme' is distinct from 'oui' then raise exception 'Confirmez la décision et la date de fin dans les 366 jours';end if;
  end if;
  insert into edu_demo.decisions44(lien,auteur,objet,choix,fin) values(personne,p.id,objet,choix,fin) returning id into ref;
 elsif op='incident' and est_incident then
  if nullif(btrim(payload->>'lieu'),'') is null or nullif(btrim(payload->>'faits'),'') is null or nullif(btrim(payload->>'actions'),'') is null then raise exception 'Lieu, faits et actions obligatoires';end if;
  insert into edu_demo.incidents44(enfant,auteur,lieu,faits,actions) values(ident,p.id,payload->>'lieu',payload->>'faits',payload->>'actions') returning id into ref;
 elsif op='clore' and est_incident and nullif(btrim(payload->>'bilan'),'') is not null then
  update edu_demo.incidents44 set cloture=now(),cloture_par=p.id,bilan=payload->>'bilan' where id=(payload->>'id')::bigint and enfant=ident and cloture is null returning id into ref;
  if not found then raise exception 'Incident déjà clos ou introuvable';end if;
 elsif op='appel' and est_urgence then
  if not exists(select 1 from edu_demo.liens42 l where l.id=personne and l.enfant=ident and edu_demo.actif42(l) and l.urgence is not null) or coalesce(payload->>'resultat','') not in ('Joint','Sans réponse','À rappeler') then raise exception 'Contact ou résultat indisponible';end if;
  insert into edu_demo.appels44(enfant,auteur,lien,resultat) values(ident,p.id,personne,payload->>'resultat') returning id into ref;
 elsif op is distinct from 'lire' then raise exception 'Action non autorisée';end if;
 insert into edu_demo.audit44(site,acteur,action,enfant,reference) values(p.site,p.id,op,ident,ref);
 if ident is not null then
  if est_admin or est_urgence then
   select coalesce(jsonb_agg(jsonb_build_object('id',l.id,'nom',a.nom,'relation',l.relation,
    'tel',case when est_urgence and l.urgence is not null then a.tel end,'priorite',case when est_urgence then l.urgence end,
    'legal',est_admin and 'legal'=any(l.droits),'autorise',est_admin and h.lien is not null,
    'compte',est_admin and exists(select 1 from edu_demo.profils where id=a.profil and site=p.site)) order by l.urgence nulls last,l.id),'[]') into contacts
   from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte left join edu_demo.habilitations44 h on h.lien=l.id
   where l.enfant=ident and edu_demo.actif42(l) and ((est_admin and 'legal'=any(l.droits)) or (est_urgence and l.urgence is not null));
  end if;
  if est_medical or est_parent then
   select coalesce(jsonb_agg(jsonb_build_object('lien',l.id,'nom',a.nom,
    'declaration',(select to_jsonb(d)-'auteur' from edu_demo.declarations44 d where d.lien=l.id order by d.id desc limit 1),
    'decisions',coalesce((select jsonb_agg((to_jsonb(y)-'auteur')||jsonb_build_object('expire',y.fin<jour) order by y.id desc) from
     (select distinct on (lower(z.objet)) z.* from edu_demo.decisions44 z where z.lien=l.id order by lower(z.objet),z.id desc)y),'[]')) order by l.id),'[]') into fiche
   from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte join edu_demo.habilitations44 h on h.lien=l.id
   where l.enfant=ident and edu_demo.actif42(l) and 'legal'=any(l.droits) and (est_medical or a.profil=p.id);
  end if;
 end if;
 return jsonb_build_object('parent',est_parent,'admin',est_admin,'urgence',est_urgence,'incident',est_incident,'medical',est_medical,'contacts',contacts,'fiches',fiche,'jour',jour,
  'incidents',case when est_incident and ident is not null then coalesce((select jsonb_agg(to_jsonb(z) order by id desc) from edu_demo.incidents44 z where z.enfant=ident),'[]') end,
  'appels',case when est_urgence and ident is not null then coalesce((select jsonb_agg(to_jsonb(z) order by id desc) from edu_demo.appels44 z where z.enfant=ident),'[]') end,
  'audit',case when est_admin and ident is not null then coalesce((select jsonb_agg(to_jsonb(z)) from (select * from edu_demo.audit44 where enfant=ident order by id desc limit 30)z),'[]') end,
  'rows',coalesce((select jsonb_agg(jsonb_build_object('id',i.id,'nom',coalesce(i.corrections->>'enfant',u.enfant),'matricule',i.matricule,'classe',u.groupe) order by u.enfant)
    from edu_demo.identites41 i join lateral (select * from edu_demo.parcours41 k where k.identite=i.id order by k.annee desc limit 1)u on true
    where i.site=p.site and not i.archive and u.sortie is null and (not est_parent or exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte join edu_demo.habilitations44 h on h.lien=l.id where l.enfant=i.id and a.profil=p.id and edu_demo.actif42(l) and 'legal'=any(l.droits)))),'[]'));
end;$$;
revoke all on function public.edu_sante(text,jsonb) from public,anon;
grant execute on function public.edu_sante(text,jsonb) to authenticated;
