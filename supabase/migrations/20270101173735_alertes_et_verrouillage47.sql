-- Les anciens chemins directs ne doivent pas contourner le contrôle de mandat.
revoke usage on schema edu_docs from public,anon,authenticated;
revoke execute on all functions in schema edu_docs from public,anon,authenticated;
create function edu_interne47.alerte() returns jsonb language sql stable security definer set search_path='' as $$
 select jsonb_build_object('total',count(*),'dernier',coalesce(max(j.id),0))
 from edu_demo.profils p join edu_demo.mouv46 t on p.site in(t.origine,t.destination)
 join edu_demo.trace47 j on j.ref=t.id
 where p.auth_id=auth.uid() and (
 (p.fonction='direction' and (p.site=t.origine or exists(select 1 from edu_demo.trace47 a where a.ref=t.id and a.etape='transmis')))
 or (p.id=t.auteur and exists(select from edu_demo.liens42 l join edu_demo.adultes42 aa on aa.id=l.adulte where l.enfant=t.enfant and aa.profil=p.id and 'legal'=any(l.droits) and edu_demo.actif42(l)))
 or (p.fonction='eleve' and p.site=t.origine and exists(select from edu_demo.cycle32 where dossier=t.dossier and eleve=p.id)));
$$;
create function public.edu_alerte46() returns jsonb language sql stable security invoker set search_path='' as $$select edu_interne47.alerte();$$;
revoke execute on function public.edu_alerte46(),edu_interne47.alerte() from public,anon;
grant execute on function public.edu_alerte46(),edu_interne47.alerte() to authenticated;
