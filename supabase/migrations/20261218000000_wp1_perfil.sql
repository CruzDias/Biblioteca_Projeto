-- WP#1 — RF-01: morada e fotografia do perfil.
--
-- Correr no SQL Editor DEPOIS de 20261212000000_wp1_pessoas_auth.sql.
-- Aditiva e repetível.

alter table public.pessoas
  add column if not exists morada text;

grant select on public.pessoas to authenticated;
grant update (nome, telemovel, morada, foto, interesses)
  on public.pessoas to authenticated;

-- Um "bucket" é uma pasta de topo no Storage. `public = false` significa que só
-- se acede com permissão. 5242880 bytes = 5 MB.
-- Fotografias num "bucket" PRIVADO (NF-FIS02): até 5 MB, só imagens.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', false, 5242880,
        array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- Cada conta só escreve na pasta com o seu próprio id.
drop policy if exists fotos_insert_own on storage.objects;
-- `storage.foldername(name))[1]` é a primeira pasta do caminho do ficheiro.
create policy fotos_insert_own on storage.objects
  for insert to authenticated
  with check (bucket_id = 'fotos'
    and (storage.foldername(name))[1] = auth.uid()::text);

-- Vê a fotografia o próprio e o bibliotecário (NF-F02).
drop policy if exists fotos_select on storage.objects;
create policy fotos_select on storage.objects
  for select to authenticated
  using (bucket_id = 'fotos'
    and ((storage.foldername(name))[1] = auth.uid()::text
      or public.is_bibliotecario()));
