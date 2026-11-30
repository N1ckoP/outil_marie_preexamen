-- =====================================================================================
-- Billet 31 - Politiques de stockage Supabase (l'equivalent, chez Supabase, de storage.rules)
-- A executer dans : Supabase Dashboard > SQL Editor > Run
-- =====================================================================================
--
-- CE FICHIER EST A ECRIRE. Rien n'est fourni : a vous de produire le SQL, par le moyen que
-- vous voulez, puis de l'executer dans SQL Editor.
--
-- Prerequis cote console : Authentication > Sign In / Providers > Third-Party Auth
--                          > Add provider > Firebase, avec l'ID de votre projet Firebase.
--
-- Ce que le code de l'application attend de ce script :
--
--   1. Un bucket nomme exactement "profile-photos" (voir PROFILE_PHOTOS_BUCKET dans
--      src/supabase/config.ts), PRIVE : aucune URL publique ne doit fonctionner, puisque
--      l'affichage passe par une URL signee (createSignedUrl).
--   2. Une limite de 2 Mo par fichier et les images seulement, pour rester coherent avec
--      la validation de src/services/profile-photo.ts (MAX_BYTES, ALLOWED_TYPES).
--   3. Des politiques qui isolent les utilisateurs les uns des autres : chacun ne peut lire,
--      ajouter, remplacer et effacer que les fichiers de SON dossier. Le chemin utilise par
--      l'application est "<uid>/avatar" (voir cheminPhoto dans profile-photo.ts), donc le
--      premier segment du chemin est l'UID de l'utilisateur.
--   4. L'UID en question est celui du jeton Firebase verifie par Third-Party Auth : les
--      politiques doivent le lire dans le jeton, et refuser un jeton qui ne vient pas de
--      VOTRE projet Firebase.
--
-- Verification : une fois connecte dans l'application, le televersement d'une photo doit
-- reussir, et la photo doit s'afficher. Un echec "new row violates row-level security
-- policy" signifie que les politiques ne reconnaissent pas l'utilisateur.


-- Votre script a partir d'ici :

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('profile-photos', 'profile-photos', false, 2097152,
        array['image/png', 'image/jpeg', 'image/webp', 'image/gif'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- ID du projet Firebase : examen-pratique-cd5b0.
-- Le jeton Firebase porte iss = https://securetoken.google.com/<id> et aud = <id>.
create or replace function public.firebase_uid_valide() returns text
language sql stable as $$
  select case
    when auth.jwt() ->> 'iss' = 'https://securetoken.google.com/examen-pratique-cd5b0'
     and auth.jwt() ->> 'aud' = 'examen-pratique-cd5b0'
    then auth.jwt() ->> 'sub'
  end
$$;

drop policy if exists "photos: lire la sienne" on storage.objects;
drop policy if exists "photos: ajouter la sienne" on storage.objects;
drop policy if exists "photos: remplacer la sienne" on storage.objects;
drop policy if exists "photos: effacer la sienne" on storage.objects;

create policy "photos: lire la sienne" on storage.objects for select
  using (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = public.firebase_uid_valide());

create policy "photos: ajouter la sienne" on storage.objects for insert
  with check (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = public.firebase_uid_valide());

create policy "photos: remplacer la sienne" on storage.objects for update
  using (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = public.firebase_uid_valide())
  with check (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = public.firebase_uid_valide());

create policy "photos: effacer la sienne" on storage.objects for delete
  using (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = public.firebase_uid_valide());
