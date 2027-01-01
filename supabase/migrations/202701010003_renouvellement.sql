-- Une nouvelle rentrée peut avoir d'autres champs ou un autre ordre.
create function edu_demo.nouvelle_fiche() returns trigger language plpgsql set search_path='' as $$
begin
 if new.origine is not null then
  new.fiche:=(select coalesce(jsonb_object_agg(k,v),'{}'::jsonb) from jsonb_each(new.fiche) as e(k,v) where k !~ '^extra[0-9]+$');
 end if;
 return new;
end;$$;
revoke all on function edu_demo.nouvelle_fiche() from public,anon,authenticated;
create trigger nouvelle_fiche before insert on edu_demo.candidatures for each row execute function edu_demo.nouvelle_fiche();
