-- Les champs du référentiel ont une clé stable, indépendante de la campagne.
alter table edu_demo.sites add column champs41 text[] not null default '{}';
alter table edu_demo.identites41 add column complements jsonb not null default '{}';
alter function public.edu_referentiel(text,jsonb) rename to referentiel_initial;
alter function public.referentiel_initial(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.referentiel_initial(text,jsonb) from public,anon,authenticated;
create function public.edu_referentiel(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype; s edu_demo.sites%rowtype; r jsonb; k text:=btrim(payload->>'champ');v text:=nullif(btrim(payload->>'valeur'),'');m text:=nullif(btrim(payload->>'motif'),''); n bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 select * into strict s from edu_demo.sites where id=p.site;
 if op='champ' and p.fonction='direction' then
  if coalesce(length(k),0) not between 2 and 50 then raise exception 'Nom de champ invalide';end if;
  update edu_demo.sites set champs41=array_append(champs41,k) where id=p.site and cardinality(champs41)<20 and not exists(select 1 from unnest(champs41)t where lower(t)=lower(k)) returning * into s;
  if not found then raise exception 'Champ déjà défini ou limite de 20 champs atteinte';end if;
  insert into edu_demo.evenements33(site,acteur,action,details) values(p.site,p.id,op,jsonb_build_object('champ',k));
  op:='lire';
 elsif op='complement' and (p.fonction='direction' or p.id=s.secretaire) then
  if k is null or not(k=any(s.champs41)) or v is null or length(v)>180 or m is null or length(m)>500 then raise exception 'Vérifiez le champ et le motif';end if;
  update edu_demo.identites41 set complements=complements||jsonb_build_object(k,v),version=version+1 where site=p.site and id=(payload->>'id')::bigint and version=(payload->>'version')::int and not archive returning id into n;
  if not found then raise exception 'Dossier indisponible. Actualisez.';end if;
  insert into edu_demo.journal41(identite,auteur,action,motif,champ,valeur) values(n,p.id,op,m,k,v);
  op:='lire';
 elsif k ~ '^extra[0-9]+$' and op='modifier' then raise exception 'La fiche de campagne est conservée. Utilisez les champs du référentiel.';
 end if;
 r:=edu_demo.referentiel_initial(op,payload);
 if (r->>'bureau')::bool or p.fonction='parent' then
  r:=r||jsonb_build_object('champs41',s.champs41,'rows',coalesce((select jsonb_agg(item||jsonb_build_object('complements',i.complements) order by ord)
   from jsonb_array_elements(r->'rows') with ordinality z(item,ord) join edu_demo.identites41 i on i.id=(item->>'id')::bigint and i.site=p.site),'[]'));
 end if;
 return r;
end;$$;
revoke all on function public.edu_referentiel(text,jsonb) from public,anon;
grant execute on function public.edu_referentiel(text,jsonb) to authenticated;
