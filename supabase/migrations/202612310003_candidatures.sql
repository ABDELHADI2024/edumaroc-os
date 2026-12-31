create table edu_demo.candidatures(
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, parent text not null references edu_demo.profils,
 annee text not null default '2027/2028', enfant text not null, naissance date not null, niveau text not null,
 etat text not null check(etat in ('brouillon','envoye','complement','admis','refuse')),
 motif text, version int not null default 1, modifie timestamptz not null default now());
create unique index candidature_unique on edu_demo.candidatures(parent,site,annee,lower(enfant),naissance);
alter table edu_demo.candidatures enable row level security;
revoke all on edu_demo.candidatures from public,anon,authenticated;
create function public.edu_candidature(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; d edu_demo.candidatures%rowtype;
 enfant_nom text:=regexp_replace(btrim(payload->>'enfant'),'[[:space:]]+',' ','g');
 n text:=payload->>'niveau'; naissance_date date:=(payload->>'naissance')::date;
 message text:=nullif(btrim(payload->>'motif'),'');
begin
 select * into p from edu_demo.profils where auth_id=auth.uid();
 if p.id is null or p.fonction not in ('parent','direction') then raise exception 'Accès indisponible'; end if;
 if op is distinct from 'lire' then
  if payload->>'id' is not null then
   select * into d from edu_demo.candidatures where site=p.site and id=(payload->>'id')::bigint and
   (p.fonction='parent' and parent=p.id or p.fonction='direction' and etat='envoye') for update;
   if d.id is null or d.version is distinct from (payload->>'version')::int then raise exception 'Dossier modifié ou indisponible. Actualisez.'; end if;
  end if;
  if p.fonction='parent' and op in ('brouillon','envoye') and (d.id is null or d.etat in ('brouillon','complement')) then
   if coalesce(length(enfant_nom),0) not between 2 and 100 or naissance_date is null or naissance_date not between date '2000-01-01' and current_date or n is null or n not in ('CP','CE1','CE2','CM1','CM2','6e','1AC','2AC','3AC','TC','1BAC','2BAC') then raise exception 'Vérifiez le nom, la naissance et le niveau'; end if;
   if d.id is null then
    insert into edu_demo.candidatures(site,parent,enfant,naissance,niveau,etat) values(p.site,p.id,enfant_nom,naissance_date,n,op);
   else
    update edu_demo.candidatures set enfant=enfant_nom,naissance=naissance_date,niveau=n,etat=op,version=version+1,modifie=now() where id=d.id;
   end if;
  elsif p.fonction='direction' and d.etat='envoye' and op in ('complement','admis','refuse') then
   if (op<>'admis' and message is null) or length(message)>500 then raise exception 'Précisez le motif en 500 caractères maximum'; end if;
   update edu_demo.candidatures set etat=op,motif=message,version=version+1,modifie=now() where id=d.id;
  else raise exception 'Action indisponible'; end if;
 end if;
 return coalesce((select jsonb_agg(to_jsonb(c)-'parent'-'site' order by c.modifie desc) from edu_demo.candidatures c
 where c.site=p.site and (p.fonction='parent' and c.parent=p.id or p.fonction='direction' and c.etat<>'brouillon')),'[]'::jsonb);
exception when unique_violation then raise exception 'Dossier existant pour cet enfant. Ouvrez sa fiche.';
end;$$;
revoke all on function public.edu_candidature(text,jsonb) from public,anon;
grant execute on function public.edu_candidature(text,jsonb) to authenticated;
