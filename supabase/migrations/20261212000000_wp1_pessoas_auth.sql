-- =========================================================================
-- PARA ESTUDAR
-- Uma "migration" é um guião SQL que altera a base de dados. Três ideias:
--   - RLS (Row Level Security): regras sobre QUE LINHAS cada pessoa vê;
--   - GRANT: permissão para usar a tabela ou certas colunas;
--   - TRIGGER: função que corre sozinha quando algo acontece.
-- Para ler uma linha é preciso o GRANT *e* uma política RLS que deixe.
-- =========================================================================

-- WP#1 — Leitores: liga `pessoas` ao Supabase Auth, número de leitor e RLS.
--
-- Aditiva e repetível: só acrescenta o que falta, não apaga nem altera
-- colunas existentes. Correr no SQL Editor do Supabase.
--
-- Assume que `pessoas` tem pelo menos: id, tipo ('leitor' | 'bibliotecario'),
-- nome, email. Se alguma coluna obrigatória (NOT NULL sem valor por defeito)
-- existir além destas, o trigger `handle_new_user` tem de a preencher.

-- 1. Colunas novas ---------------------------------------------------------

alter table public.pessoas
  -- `references` cria uma chave estrangeira para a conta de autenticação.
  -- `on delete cascade`: apagar a conta apaga também esta linha.
  add column if not exists auth_id uuid unique
    references auth.users (id) on delete cascade;

alter table public.pessoas
  add column if not exists telemovel text;

alter table public.pessoas
  add column if not exists numero_leitor integer unique;

-- Uma sequência é um contador que nunca repete números.
create sequence if not exists public.numero_leitor_seq start 1000;

-- 2. Dados já existentes ---------------------------------------------------

-- Liga a contas Auth já criadas (ex.: bibliotecários fornecidos) pelo email.
-- Só liga emails confirmados, para ninguém "roubar" um perfil existente
-- registando-se com o email de outra pessoa.
update public.pessoas p
   set auth_id = u.id
  from auth.users u
 where p.auth_id is null
   and u.email_confirmed_at is not null
   and lower(u.email) = lower(p.email);

-- Dá número de leitor aos leitores que ainda não têm.
update public.pessoas
   set numero_leitor = nextval('public.numero_leitor_seq')
 where tipo::text = 'leitor'
   and numero_leitor is null;

-- 3. Funções e trigger -----------------------------------------------------

-- Verdadeiro se o utilizador autenticado é bibliotecário. `security definer`
-- evita recursão nas políticas de `pessoas`.
create or replace function public.is_bibliotecario()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
      from public.pessoas
     where auth_id = auth.uid()
       and tipo::text = 'bibliotecario'
  );
$$;

-- `new` é a linha acabada de inserir em auth.users. `coalesce` devolve o
-- primeiro valor que não seja null.
-- Cria o perfil de LEITOR quando alguém se regista. O papel nunca vem do
-- cliente: o registo cria sempre um leitor. Se já existir uma pessoa com o
-- mesmo email, não cria nada (a ligação é feita pelo passo 2).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (select 1 from public.pessoas where lower(email) = lower(new.email)) then
    return new;
  end if;

  insert into public.pessoas (tipo, nome, email, telemovel, numero_leitor, auth_id)
  values (
    'leitor',
    coalesce(nullif(new.raw_user_meta_data ->> 'nome', ''), split_part(new.email, '@', 1)),
    new.email,
    nullif(new.raw_user_meta_data ->> 'telemovel', ''),
    nextval('public.numero_leitor_seq'),
    new.id
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
-- "Depois de cada conta criada, corre a função acima."
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 4. Segurança (RLS) — NF-F01, NF-F02 --------------------------------------

alter table public.pessoas enable row level security;

drop policy if exists pessoas_select on public.pessoas;
-- `using` é a condição que cada linha tem de cumprir. `auth.uid()` é o id de
-- quem está a fazer o pedido.
create policy pessoas_select on public.pessoas
  for select to authenticated
  using (auth_id = auth.uid() or public.is_bibliotecario());

drop policy if exists pessoas_update_own on public.pessoas;
-- `using` = que linhas pode alterar; `with check` = como podem ficar depois.
create policy pessoas_update_own on public.pessoas
  for update to authenticated
  using (auth_id = auth.uid())
  with check (auth_id = auth.uid());

-- Quem tem sessão precisa de permissão para ler a tabela; as políticas acima
-- é que limitam QUAIS linhas vê. Sem isto, a app não lê o papel.
grant select on public.pessoas to authenticated;

-- O próprio utilizador só pode alterar estes campos (não o papel nem o número).
revoke update on public.pessoas from authenticated;
grant update (nome, telemovel, foto, interesses) on public.pessoas to authenticated;
