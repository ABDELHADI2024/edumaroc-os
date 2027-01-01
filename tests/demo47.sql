do $$
declare k bigint;i bigint;
begin
 if exists(select 1 from edu_demo.cycle32 where eleve='agdal-eleve') then return;end if;
 k:=edu_demo.creer('agdal','agdal-parent','{"enfant":"Lina Amrani","niveau":"6e","naissance":"2016-03-19","tel":"0000000000","tuteur":"Test Agdal"}','inscrit');
 update edu_demo.cycle32 set confirmation=now(),matricule='AUTO',eleve='agdal-eleve',classe=(select id from edu_demo.classes32 where site='agdal' and nom='6e A' and annee='2027/2028') where dossier=k;
 select identite into strict i from edu_demo.parcours41 where dossier=k;
 update edu_demo.liens42 set droits=array_append(droits,'legal') where enfant=i;
end;$$;
