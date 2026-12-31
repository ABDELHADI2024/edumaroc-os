-- Jeu de préparation pour un nouveau projet de développement uniquement.
-- Aucun utilisateur Auth, mot de passe, clé ou accès public.
begin;
create schema if not exists edu_demo;
revoke all on schema edu_demo from public, anon, authenticated;
create table if not exists edu_demo.clients (
 id text primary key, nom text not null, type_client text not null check(type_client in ('groupe','ecole'))
);
create table if not exists edu_demo.sites (
 id text primary key, client text not null references edu_demo.clients, nom text not null
);
create table if not exists edu_demo.profils (
 id text primary key, email text unique not null, fonction text not null,
 site text not null references edu_demo.sites, auth_id uuid unique references auth.users(id)
);
alter table edu_demo.clients enable row level security;
alter table edu_demo.sites enable row level security;
alter table edu_demo.profils enable row level security;
insert into edu_demo.clients values ('atlas','Groupe Atlas','groupe'),('manar','École Al Manar','ecole') on conflict do nothing;
insert into edu_demo.sites values ('agdal','atlas','Atlas Agdal'),('riad','atlas','Atlas Hay Riad'),('sale','manar','Al Manar Salé') on conflict do nothing;
insert into edu_demo.profils(id,email,fonction,site)
select s.id||'-'||r.nom,r.nom||'.'||s.id||'@example.invalid',r.nom,s.id
from (values ('agdal'),('sale')) as s(id)
cross join (values ('enseignant'),('surveillance'),('parent'),('eleve'),('direction')) as r(nom)
on conflict do nothing;
commit;
select site,count(*) as profils from edu_demo.profils group by site;
