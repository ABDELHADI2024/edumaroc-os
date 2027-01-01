-- Les circuits V3.2 et V4.6 partagent le verrou du dossier de départ.
create function edu_interne47.exclusif() returns trigger language plpgsql security definer set search_path='' as $$
begin
 perform 1 from edu_demo.cycle32 where dossier=new.dossier and sortie is null for update;
 if not found then raise exception 'Inscription source inactive';end if;
 if tg_table_name='transfert32' then
  if exists(select 1 from edu_demo.mouv46 where dossier=new.dossier and etat in ('demandé','transmis','accepté','validé') and fin>now())
   or exists(select from edu_demo.parcours41 u join edu_demo.identites41 i on i.id=u.identite where u.dossier=new.dossier and i.archive)
  then raise exception 'Dossier archivé ou transfert déjà ouvert';end if;
 elsif exists(select 1 from edu_demo.transfert32 where dossier=new.dossier and (cible is not null or expiration>now()))
 then raise exception 'Transfert déjà ouvert';end if;
 return new;
end;$$;
revoke all on function edu_interne47.exclusif() from public,anon,authenticated;
create trigger exclusif46 before insert or update on edu_demo.transfert32 for each row execute function edu_interne47.exclusif();
create trigger exclusif46 before insert on edu_demo.mouv46 for each row execute function edu_interne47.exclusif();
