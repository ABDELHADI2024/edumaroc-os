-- V4.4 · séparation des données de santé, des décisions et du journal d’urgence
create table edu_demo.habilitations44(lien bigint primary key references edu_demo.liens42,acteur text references edu_demo.profils,instant timestamptz default now());
create table edu_demo.declarations44(id bigint generated always as identity primary key,lien bigint not null references edu_demo.liens42,
 auteur text references edu_demo.profils,allergies text not null,traitements text not null,precautions text not null,instant timestamptz default now());
create table edu_demo.decisions44(id bigint generated always as identity primary key,lien bigint not null references edu_demo.liens42,
 auteur text references edu_demo.profils,objet text not null,choix text not null check(choix in ('accord','refus','retrait')),fin date not null,instant timestamptz default now());
create table edu_demo.incidents44(id bigint generated always as identity primary key, enfant bigint not null references edu_demo.identites41,
 auteur text references edu_demo.profils,lieu text not null,faits text not null,actions text not null,
 instant timestamptz default now(),cloture timestamptz,cloture_par text references edu_demo.profils,bilan text);
create table edu_demo.appels44(id bigint generated always as identity primary key,enfant bigint not null references edu_demo.identites41,
 auteur text references edu_demo.profils,lien bigint references edu_demo.liens42,resultat text not null,instant timestamptz default now());
create table edu_demo.audit44(id bigint generated always as identity primary key,site text not null references edu_demo.sites,
 acteur text not null references edu_demo.profils,action text not null, enfant bigint,instant timestamptz default now(),reference bigint);
do $$declare t text;begin
 foreach t in array array['habilitations44','declarations44','decisions44','incidents44','appels44','audit44'] loop
 execute format('alter table edu_demo.%I enable row level security',t);
 execute format('revoke all on edu_demo.%I from public,anon,authenticated',t);
 end loop;
end;$$;
create index on edu_demo.declarations44(lien,id desc);
create index on edu_demo.decisions44(lien,objet,id desc);
create index on edu_demo.incidents44(enfant,id desc);
create index on edu_demo.appels44(enfant,id desc);
create function edu_demo.retire44() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.suspendu or not('legal'=any(new.droits)) or new.fin is distinct from old.fin or new.debut is distinct from old.debut then
  delete from edu_demo.habilitations44 where lien=new.id;
 end if;
 return new;
end;$$;
revoke all on function edu_demo.retire44() from public,anon,authenticated;
create trigger retire44 after update on edu_demo.liens42 for each row execute function edu_demo.retire44();
create function public.edu_sante(op text default 'lire',payload jsonb default '{}') returns jsonb language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; droits text[];admin boolean;parent boolean;medical boolean;incident boolean;urgence boolean;
 ident bigint:=(payload->>'enfant')::bigint;personne bigint:=(payload->>'lien')::bigint;ref bigint;fiche jsonb;contacts jsonb;historique jsonb;
 jour date:=timezone('Africa/Casablanca',now())::date; objet text:=btrim(payload->>'objet'); choix text:=payload->>'choix';fin date; precedent edu_demo.decisions44%rowtype; identite edu_demo.identites41%rowtype;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if not edu_demo.actif(p.site,'sante') then raise exception 'Santé non activée pour ce site';end if;
 droits:=edu_demo.autorisations(p.id,p.site);
 admin:=p.fonction='direction';parent:=p.fonction='parent';medical:='sante_lire'=any(droits);incident:='sante_evenement'=any(droits);urgence:='urgence'=any(droits);
 if not (admin or parent or medical or incident or urgence) then raise exception 'Aucune habilitation santé';end if;
 if length(payload::text)>5500 then raise exception 'Réduisez la longueur des renseignements';end if;
 if ident is not null then
  select * into identite from edu_demo.identites41 i where i.id=ident and not archive and site=p.site and
   (select u.sortie is null from edu_demo.parcours41 u where u.identite=i.id order by u.annee desc limit 1) for update;
  if identite.id is null then raise exception 'Fiche indisponible';end if;
  if parent then
   select l.id into personne from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte join edu_demo.habilitations44 h on h.lien=l.id
   where a.profil=p.id and l.enfant=ident and edu_demo.actif42(l) and 'legal'=any(l.droits) for update of l;
   if personne is null then raise exception 'Habilitation parentale requise';end if;
  end if;
 elsif op is distinct from 'lire' then raise exception 'Sélectionnez un élève';end if;
 if op in ('autoriser','revoquer') and admin then
  perform 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte where l.id=personne and l.enfant=ident and
   (op='revoquer' or (edu_demo.actif42(l) and 'legal'=any(l.droits) and a.profil is not null and exists(select 1 from edu_demo.profils where id=a.profil and site=p.site))) for update of l;
  if not found then raise exception 'Responsable légal actif et compte du site requis';end if;
  if op='autoriser' then insert into edu_demo.habilitations44(lien,acteur) values(personne,p.id) on conflict do nothing;
  else delete from edu_demo.habilitations44 where lien=personne;end if;ref:=personne;
 elsif op='declarer' and parent then
  if (select max(id) from edu_demo.declarations44 where lien=personne) is distinct from (payload->>'precedent')::bigint then raise exception 'Déclaration modifiée. Actualisez.';end if;
  if nullif(btrim(payload->>'allergies'),'') is null or nullif(btrim(payload->>'traitements'),'') is null or nullif(btrim(payload->>'precautions'),'') is null then raise exception 'Renseignez les trois rubriques, même si aucune information n’est disponible';end if;
  insert into edu_demo.declarations44(lien,auteur,allergies,traitements,precautions) values(personne,p.id,payload->>'allergies',payload->>'traitements',payload->>'precautions') returning id into ref;
 elsif op='decision' and parent then
  if coalesce(length(objet),0) not between 3 and 200 or coalesce(choix,'') not in ('accord','refus','retrait') then raise exception 'Objet et décision obligatoires';end if;
  select z.* into precedent from edu_demo.decisions44 z where z.lien=personne and lower(z.objet)=lower(btrim(payload->>'objet')) order by id desc limit 1;
  if choix='retrait' then
   if precedent.id is null or precedent.choix<>'accord' or precedent.id is distinct from (payload->>'precedent')::bigint then raise exception 'Accord déjà modifié';end if;fin:=jour;
  else
   fin:=(payload->>'fin')::date;
   if fin is null or fin not between jour and jour+366 or payload->>'confirme' is distinct from 'oui' then raise exception 'Confirmez la décision et la date de fin dans les 366 jours';end if;
  end if;
  insert into edu_demo.decisions44(lien,auteur,objet,choix,fin) values(personne,p.id,objet,choix,fin) returning id into ref;
 elsif op='incident' and incident then
  if nullif(btrim(payload->>'lieu'),'') is null or nullif(btrim(payload->>'faits'),'') is null or nullif(btrim(payload->>'actions'),'') is null then raise exception 'Lieu, faits et actions obligatoires';end if;
  insert into edu_demo.incidents44(enfant,auteur,lieu,faits,actions) values(ident,p.id,payload->>'lieu',payload->>'faits',payload->>'actions') returning id into ref;
 elsif op='clore' and incident and nullif(btrim(payload->>'bilan'),'') is not null then
  update edu_demo.incidents44 set cloture=now(),cloture_par=p.id,bilan=payload->>'bilan' where id=(payload->>'id')::bigint and enfant=ident and cloture is null returning id into ref;
  if not found then raise exception 'Incident déjà clos ou introuvable';end if;
 elsif op='appel' and urgence then
  if not exists(select 1 from edu_demo.liens42 l where l.id=personne and l.enfant=ident and edu_demo.actif42(l) and l.urgence is not null) or coalesce(payload->>'resultat','') not in ('Joint','Sans réponse','À rappeler') then raise exception 'Contact ou résultat indisponible';end if;
  insert into edu_demo.appels44(enfant,auteur,lien,resultat) values(ident,p.id,personne,payload->>'resultat') returning id into ref;
 elsif op is distinct from 'lire' then raise exception 'Action non autorisée';end if;
 insert into edu_demo.audit44(site,acteur,action,enfant,reference) values(p.site,p.id,op,ident,ref);
 if ident is not null then
  if admin or urgence then
   select coalesce(jsonb_agg(jsonb_build_object('id',l.id,'nom',a.nom,'relation',l.relation,
    'tel',case when urgence and l.urgence is not null then a.tel end,'priorite',case when urgence then l.urgence end,
    'legal',admin and 'legal'=any(l.droits),'autorise',admin and h.lien is not null,
    'compte',admin and exists(select 1 from edu_demo.profils where id=a.profil and site=p.site)) order by l.urgence nulls last,l.id),'[]') into contacts
   from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte left join edu_demo.habilitations44 h on h.lien=l.id
   where l.enfant=ident and edu_demo.actif42(l) and ((admin and 'legal'=any(l.droits)) or (urgence and l.urgence is not null));
  end if;
  if medical or parent then
   select coalesce(jsonb_agg(jsonb_build_object('lien',l.id,'nom',a.nom,
    'declaration',(select to_jsonb(d)-'auteur' from edu_demo.declarations44 d where d.lien=l.id order by d.id desc limit 1),
    'decisions',coalesce((select jsonb_agg((to_jsonb(y)-'auteur')||jsonb_build_object('expire',y.fin<jour) order by y.id desc) from
     (select distinct on (lower(z.objet)) z.* from edu_demo.decisions44 z where z.lien=l.id order by lower(z.objet),z.id desc)y),'[]')) order by l.id),'[]') into fiche
   from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte join edu_demo.habilitations44 h on h.lien=l.id
   where l.enfant=ident and edu_demo.actif42(l) and 'legal'=any(l.droits) and (medical or a.profil=p.id);
  end if;
 end if;
 return jsonb_build_object('parent',parent,'admin',admin,'urgence',urgence,'incident',incident,'medical',medical,'contacts',contacts,'fiches',fiche,'jour',jour,
  'incidents',case when incident and ident is not null then coalesce((select jsonb_agg(to_jsonb(z) order by id desc) from edu_demo.incidents44 z where z.enfant=ident),'[]') end,
  'appels',case when urgence and ident is not null then coalesce((select jsonb_agg(to_jsonb(z) order by id desc) from edu_demo.appels44 z where z.enfant=ident),'[]') end,
  'audit',case when admin and ident is not null then coalesce((select jsonb_agg(to_jsonb(z)) from (select * from edu_demo.audit44 where enfant=ident order by id desc limit 30)z),'[]') end,
  'rows',coalesce((select jsonb_agg(jsonb_build_object('id',i.id,'nom',coalesce(i.corrections->>'enfant',u.enfant),'matricule',i.matricule,'classe',u.groupe) order by u.enfant)
    from edu_demo.identites41 i join lateral (select * from edu_demo.parcours41 k where k.identite=i.id order by k.annee desc limit 1)u on true
    where i.site=p.site and not i.archive and u.sortie is null and (not parent or exists(select 1 from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte join edu_demo.habilitations44 h on h.lien=l.id where l.enfant=i.id and a.profil=p.id and edu_demo.actif42(l) and 'legal'=any(l.droits)))),'[]'));
end;$$;
revoke all on function public.edu_sante(text,jsonb) from public,anon;
grant execute on function public.edu_sante(text,jsonb) to authenticated;
