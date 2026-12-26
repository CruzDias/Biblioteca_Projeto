-- WP#1 — RF-04: sugestões de livros pelos interesses.
--
-- Correr no SQL Editor DEPOIS de 20261219000000_wp1_eliminar_conta.sql.
-- Repetível.
--
-- PARA ESTUDAR: as tabelas `livros`, `exemplares`, `autores` e
-- `autores_livros` já existem, mas quem tem sessão ainda não tem permissão
-- para as ler. Damos o GRANT (poder usar a tabela) e uma política RLS (que
-- linhas vê). O catálogo é público para quem tem conta, por isso a condição
-- é `true`: todas as linhas.
--
-- Só damos leitura (`select`). Acrescentar livros é coisa do bibliotecário e
-- fica para o WP#2.

grant select on public.livros, public.exemplares,
                public.autores, public.autores_livros
  to authenticated;

alter table public.livros enable row level security;
alter table public.exemplares enable row level security;
alter table public.autores enable row level security;
alter table public.autores_livros enable row level security;

drop policy if exists livros_select on public.livros;
create policy livros_select on public.livros
  for select to authenticated using (true);

drop policy if exists exemplares_select on public.exemplares;
create policy exemplares_select on public.exemplares
  for select to authenticated using (true);

drop policy if exists autores_select on public.autores;
create policy autores_select on public.autores
  for select to authenticated using (true);

drop policy if exists autores_livros_select on public.autores_livros;
create policy autores_livros_select on public.autores_livros
  for select to authenticated using (true);
