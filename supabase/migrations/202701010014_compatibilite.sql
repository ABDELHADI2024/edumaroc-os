alter function public.edu_famille(text,jsonb) rename to famille42;
alter function public.famille42(text,jsonb) set schema edu_demo;
revoke all on function edu_demo.famille42(text,jsonb) from public,anon,authenticated;
create function public.edu_famille(op text default 'lire',payload jsonb default '{}') returns jsonb
language plpgsql security definer set search_path='' as $$
declare r jsonb;
begin
 r:=edu_demo.famille42(op,payload);
 if r->>'parent'='true' then
  r:=jsonb_set(r,'{rows}',coalesce((select jsonb_agg(case when edu_demo.actif(i.site,'assiduite') then x else x-'assiduite' end order by ord)
   from jsonb_array_elements(r->'rows') with ordinality z(x,ord)
   join edu_demo.identites41 i on i.id=(x->>'id')::bigint),'[]'));
 end if;
 return r;
end;$$;
revoke all on function public.edu_famille(text,jsonb) from public,anon;
grant execute on function public.edu_famille(text,jsonb) to authenticated;
