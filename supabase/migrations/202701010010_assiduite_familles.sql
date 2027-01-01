-- Pont explicite vers le registre antérieur. Aucun rapprochement par nom.
create table edu_demo.historique42(
 site text not null,numero int not null,enfant bigint primary key,
 foreign key(site,numero) references edu_demo.eleves,foreign key(site,enfant) references edu_demo.identites41(site,id),unique(site,numero));
alter table edu_demo.historique42 enable row level security;
revoke all on edu_demo.historique42 from public,anon,authenticated;
alter table edu_demo.liens42 drop constraint liens42_droits_check;
alter table edu_demo.liens42 add constraint liens42_droits_check check(droits<@array['legal','finance','scolarite','documents','sortie','gestion','assiduite']);
create function edu_demo.autorise42() returns boolean language sql stable security definer set search_path='' as $$
 select not exists(select 1 from edu_demo.profils p join edu_demo.liens l on l.profil=p.id
 join edu_demo.historique42 h on h.site=l.site and h.numero=l.numero
 where p.auth_id=auth.uid() and p.fonction='parent' and not exists(
 select 1 from edu_demo.liens42 r join edu_demo.adultes42 a on a.id=r.adulte
 where r.enfant=h.enfant and a.profil=p.id and edu_demo.actif42(r) and r.droits@>array['assiduite','gestion']))
$$;
revoke all on function edu_demo.autorise42() from public,anon;
grant execute on function edu_demo.autorise42() to authenticated;
create policy preuves42_lire on storage.objects as restrictive for select to authenticated using(bucket_id<>'edu-preuves' or edu_demo.autorise42());
create policy preuves42_depot on storage.objects as restrictive for insert to authenticated with check(bucket_id<>'edu-preuves' or edu_demo.autorise42());
alter function public.edu_assiduite(text,jsonb) rename to registre42;
alter function public.registre42(text,jsonb) set schema edu_demo;
alter function public.edu_famille(text,jsonb) rename to contacts42;
alter function public.contacts42(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.registre42(text,jsonb),edu_demo.contacts42(text,jsonb) from public,anon,authenticated;
create function public.edu_assiduite(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
begin
 if edu_demo.autorise42() then return edu_demo.registre42(op,payload);end if;
 if op is distinct from 'lire' then raise exception 'Accès à la vie scolaire suspendu';end if;
 return edu_demo.registre42('lire','{}')||'{"eleves":[],"lignes":[],"restreint":true}'::jsonb;
end;$$;
create function public.edu_famille(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare p edu_demo.profils%rowtype;r jsonb;num int;ident bigint;msg text;oldnum int;
begin
 if op='lier' then return edu_demo.contacts42(op,payload);end if;
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if op='historique' then
  if p.fonction<>'direction' then raise exception 'Direction requise';end if;
  ident:=(payload->>'enfant')::bigint;
  num:=nullif(payload->>'numero','')::int;
  msg:=nullif(btrim(payload->>'motif'),'');
  if msg is null or length(msg)>400 or not exists(select 1 from edu_demo.identites41 i where i.id=ident and i.site=p.site and not i.archive) then raise exception 'Dossier ou motif non valide';end if;
  insert into edu_demo.foyers42(enfant) values(ident) on conflict do nothing;
  update edu_demo.foyers42 set version=version+1 where enfant=ident and version=(payload->>'version')::int;
  if not found then raise exception 'Actualisez les consignes';end if;
  select numero into oldnum from edu_demo.historique42 where enfant=ident;
  if num is null then raise exception 'Le numéro du registre est requis';end if;
  if oldnum is not null and oldnum<>num then raise exception 'Rapprochement existant à vérifier avec la direction';end if;
  if not exists(select 1 from edu_demo.eleves e where e.site=p.site and e.numero=num) then raise exception 'Élève du registre indisponible';end if;
  insert into edu_demo.historique42(site,numero,enfant) values(p.site,num,ident);
  insert into edu_demo.actions42(enfant,acteur,action,motif,detail) values(ident,p.id,op,msg,jsonb_build_object('numero',num));
  op:='lire';
 end if;
 r:=edu_demo.contacts42(op,payload);
 if p.fonction='direction' then
  return r||jsonb_build_object('anciens',(select coalesce(jsonb_agg(jsonb_build_object('numero',e.numero,'nom',e.nom,'classe',e.classe,'enfant',h.enfant) order by e.numero),'[]')
   from edu_demo.eleves e left join edu_demo.historique42 h using(site,numero) where e.site=p.site));
 elsif p.fonction='parent' then
  return jsonb_set(r,'{rows}',coalesce((select jsonb_agg(item||case when item->'droits'?'assiduite' and h.enfant is not null then
   jsonb_build_object('assiduite',(select coalesce(jsonb_agg(jsonb_build_object('jour',a.jour,'heure',a.heure,'minutes',z.minutes,'etat',z.etat) order by a.jour desc,a.heure desc),'[]')
    from edu_demo.presences z join edu_demo.appels a on a.id=z.appel where z.publie and z.site=h.site and z.numero=h.numero and z.etat<>'annule'))
    else '{}'::jsonb end order by ord) from jsonb_array_elements(r->'rows') with ordinality b(item,ord) left join edu_demo.historique42 h on h.enfant=(item->>'id')::bigint),'[]'));
 end if;
 return r;
exception when unique_violation then raise exception 'Cet élève est déjà rattaché au registre';
end;$$;
revoke all on function public.edu_assiduite(text,jsonb),public.edu_famille(text,jsonb) from public,anon;
grant execute on function public.edu_assiduite(text,jsonb),public.edu_famille(text,jsonb) to authenticated;
