-- V8 · Facturation, encaissement et comptabilité de gestion.
-- Montants en centiers entiers (MAD), pièces émises immuables, encaissements idempotents.
begin;
create schema if not exists edu_fin8;
revoke all on schema edu_fin8 from public,anon,authenticated;
grant usage on schema edu_fin8 to authenticated;

create table edu_fin8.tarifs (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, objet text not null,
 niveau text, montant_cents bigint not null check(montant_cents>=0),
 devise text not null default 'MAD' check(devise='MAD'),
 date_effet date not null default current_date, actif boolean not null default true,
 created_at timestamptz not null default now()
);
create index tarifs_site_objet_idx on edu_fin8.tarifs(site,objet,date_effet desc);

create table edu_fin8.factures (
 id bigint generated always as identity primary key,
 site text not null references edu_demo.sites, annee text not null,
 identite bigint not null references edu_demo.identites41,
 payeur text references edu_demo.profils,
 objet text not null, reference text not null,
 base_cents bigint not null check(base_cents>=0),
 remise_cents bigint not null default 0 check(remise_cents>=0 and remise_cents<=base_cents),
 net_cents bigint not null check(net_cents=base_cents-remise_cents),
 echeance date,
 etat text not null default 'brouillon' check(etat in ('brouillon','emise','cloturee')),
 cree_par text not null references edu_demo.profils,
 emise_le timestamptz, version int not null default 1,
 unique(site,reference)
);
create index factures_site_identite_idx on edu_fin8.factures(site,identite,etat);

create table edu_fin8.encaissements (
 id bigint generated always as identity primary key,
 facture bigint not null references edu_fin8.factures,
 reference text not null,unique(facture,reference),
 montant_cents bigint not null check(montant_cents>0),
 mode text not null check(mode in ('carte','virement','espeches','cheque')),
 etat text not null default 'verifie' check(etat in ('declare','verifie','annule','rapproche','rembourse')),
 acteur text not null references edu_demo.profils,
 jour timestamptz not null default clock_timestamp()
);

create table edu_fin8.mouvements (
 id bigint generated always as identity primary key,
 site text not null, facture bigint not null references edu_fin8.factures,
 type text not null check(type in ('facture','remise','encaissement','avoir','remboursement')),
 montant_cents bigint not null,
 reference text not null,unique(site,reference),
 acteur text not null references edu_demo.profils,
 instant timestamptz not null default clock_timestamp()
);
create index mouvements_facture_idx on edu_fin8.mouvements(facture,id);

-- Réconciliation avec les paiements d'inscription existants : une référence déjà encaissée ne recrée pas de dette.
create table edu_fin8.reconciliation32 (
 dossier bigint primary key references edu_demo.cycle32,
 reference text not null unique,
 facture bigint not null references edu_fin8.factures,
 encaissement bigint references edu_fin8.encaissements,
 acteur text not null references edu_demo.profils,
 instant timestamptz not null default clock_timestamp()
);

alter table edu_fin8.tarifs enable row level security;
alter table edu_fin8.factures enable row level security;
alter table edu_fin8.encaissements enable row level security;
alter table edu_fin8.mouvements enable row level security;
alter table edu_fin8.reconciliation32 enable row level security;
revoke all on edu_fin8.tarifs,edu_fin8.factures,edu_fin8.encaissements,edu_fin8.mouvements,edu_fin8.reconciliation32 from public,anon,authenticated;

create schema if not exists edu_interne8;
revoke all on schema edu_interne8 from public,anon,authenticated;
grant usage on schema edu_interne8 to authenticated;

create function edu_interne8.solde_cents(p_facture bigint) returns bigint
language sql stable security definer set search_path='' as $$
 select (select net_cents from edu_fin8.factures where id=p_facture)
  + coalesce((select sum(montant_cents) from edu_fin8.mouvements
     where facture=p_facture and type in ('encaissement','avoir')),0);
$$;
revoke all on function edu_interne8.solde_cents(bigint) from public,anon,authenticated;


create function edu_interne8.finance(op text,payload jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare
 p edu_demo.profils%rowtype; f edu_fin8.factures%rowtype;
 ref bigint:=(payload->>'ref')::bigint;
 vref text:=nullif(btrim(payload->>'reference'),'');
 montant bigint:=(payload->>'montant_cents')::bigint;
 motif text:=nullif(btrim(payload->>'motif'),'');
 solde bigint;
begin
 select * into strict p from edu_demo.profils where auth_id=auth.uid();
 if p.fonction='super_admin' then raise exception 'Console plateforme uniquement';end if;
 if op is null or length(payload::text)>4500 then raise exception 'Requête invalide';end if;
 if op='lire' then
  return jsonb_build_object('site',p.site,'role',p.fonction,
   'factures',coalesce((select jsonb_agg(to_jsonb(z)||jsonb_build_object('solde_cents',edu_interne8.solde_cents(z.id)))
    from edu_fin8.factures z where z.site=p.site and z.etat='emise'
     and (p.fonction in ('direction','secretariat') or p.fonction='parent' and z.payeur=p.id and edu_demo.enfant_ok(p,z.identite,'finance')
      )),'[]'));
 end if;
 if p.fonction not in ('direction','secretariat') then raise exception 'Accès réservé à la finance du site';end if;
 if motif is null or length(motif)>300 then raise exception 'Motif obligatoire';end if;
 if op='simuler' then
  return jsonb_build_object('base_cents',(payload->>'base_cents')::bigint,
   'remise_cents',coalesce((payload->>'remise_cents')::bigint,0),
   'net_cents',(payload->>'base_cents')::bigint-coalesce((payload->>'remise_cents')::bigint,0),
   'acompte_cents',coalesce((payload->>'acompte_cents')::bigint,0),
   'reste_cents',(payload->>'base_cents')::bigint-coalesce((payload->>'remise_cents')::bigint,0)-coalesce((payload->>'acompte_cents')::bigint,0));
 elsif op='emettre' then
  if not exists(select from edu_demo.parcours41 u join edu_demo.identites41 i on u.identite=i.id where u.site=p.site and u.annee=payload->>'annee' and u.identite=(payload->>'identite')::bigint and not i.archive and u.sortie is null) then raise exception 'Élève hors périmètre';end if;
  if nullif(payload->>'payeur','') is not null and not exists(select from edu_demo.profils q where q.id=payload->>'payeur' and q.site=p.site and q.fonction='parent' and edu_demo.enfant_ok(q,(payload->>'identite')::bigint,'finance')) then raise exception 'Payeur non habilité';end if;
  if vref is null or coalesce((payload->>'base_cents')::bigint,0)<=0 then raise exception 'Référence et montant requis';end if;
  if exists(select 1 from edu_fin8.reconciliation32 r join edu_demo.candidatures c on c.id=r.dossier where r.reference=vref and c.site=p.site) then raise exception 'Paiement déjà rapproché, aucune seconde dette';end if;
  insert into edu_fin8.factures(site,annee,identite,payeur,objet,reference,base_cents,remise_cents,net_cents,echeance,etat,cree_par,emise_le)
  values(p.site,payload->>'annee',(payload->>'identite')::bigint,nullif(payload->>'payeur',''),
   payload->>'objet' ,vref,(payload->>'base_cents')::bigint,coalesce((payload->>'remise_cents')::bigint,0),
   (payload->>'base_cents')::bigint-coalesce((payload->>'remise_cents')::bigint,0),
   nullif(payload->>'echeance','')::date,'emise',p.id,now()) returning * into f;
  insert into edu_fin8.mouvements(site,facture,type,montant_cents,reference,acteur)
  values(p.site,f.id,'facture',f.net_cents,vref||'-F',p.id);
 elsif op='encaisser' then
  if ref is null or vref is null or montant is null or montant<=0 then raise exception 'Facture, référence et montant requis';end if;
  select * into f from edu_fin8.factures where id=ref and site=p.site and etat='emise' for update;
  if f.id is null then raise exception 'Facture indisponible';end if;
  if exists(select from edu_fin8.encaissements en where en.facture=f.id and en.reference=vref and en.montant_cents=montant and en.mode=coalesce(payload->>'mode','virement')) then return edu_interne8.finance('lire','{}');end if;
  if exists(select from edu_fin8.mouvements m where m.site=p.site and m.reference=vref) then raise exception 'Référence déjà utilisée';end if;
  solde:=edu_interne8.solde_cents(f.id);
  if montant>solde then raise exception 'Montant supérieur au solde';end if;
  insert into edu_fin8.encaissements(facture,reference,montant_cents,mode,acteur)
  values(f.id,vref,montant,coalesce(payload->>'mode','virement'),p.id);
  insert into edu_fin8.mouvements(site,facture,type,montant_cents,reference,acteur)
  values(p.site,f.id,'encaissement',-montant,vref,p.id);
 elsif op='avoir' then
  if ref is null or vref is null or montant is null or montant<=0 then raise exception 'Avoir et référence requis';end if;
  select * into f from edu_fin8.factures where id=ref and site=p.site and etat='emise' for update;
  if f.id is null or montant>edu_interne8.solde_cents(f.id)+coalesce((select sum(montant_cents) from edu_fin8.encaissements where facture=f.id),0) then
   raise exception 'Avoir incohérent';end if;
  insert into edu_fin8.mouvements(site,facture,type,montant_cents,reference,acteur)
  values(p.site,f.id,'avoir',-montant,vref,p.id);
 else raise exception 'Opération refusée';end if;
 return edu_interne8.finance('lire',payload);
end;$$;
revoke all on function edu_interne8.finance(text,jsonb) from public,anon,authenticated;
grant execute on function edu_interne8.finance(text,jsonb) to authenticated;
create function public.edu_finance(op text default 'lire',payload jsonb default '{}') returns jsonb
language sql security invoker set search_path='' as $$select edu_interne8.finance(op,payload);$$;
revoke all on function public.edu_finance(text,jsonb) from public,anon;
grant execute on function public.edu_finance(text,jsonb) to authenticated;
commit;
