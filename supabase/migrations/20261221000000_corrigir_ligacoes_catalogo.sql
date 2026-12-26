-- Corrige as ligações entre as tabelas do catálogo (necessário para RF-04).
--
-- Correr no SQL Editor DEPOIS de 20261220000000_wp1_sugestoes.sql.
-- Repetível: só mexe no que ainda estiver errado.
--
-- PROBLEMA ENCONTRADO na base de dados real (diferente do shema.sql):
--   1. `exemplares.livro_id` era `uuid`, mas `livros.id` é `bigint`: não é
--      possível ligar um exemplar ao seu livro.
--   2. `autores` não tinha coluna `id`, por isso `autores_livros.autor_id`
--      não tinha a que se ligar.
--
-- PARA ESTUDAR: uma chave estrangeira (foreign key) é o que diz à base de
-- dados "esta coluna aponta para a linha de outra tabela". O Supabase usa-as
-- para, num só pedido, trazer o livro com os seus autores e exemplares.
-- Para existir, a coluna e o `id` a que aponta têm de ser do MESMO tipo.
--
-- SEGURANÇA: se `exemplares` ou `autores_livros` já tiverem linhas com as
-- ligações erradas, o script pára com uma mensagem em vez de as apagar.

do $$
begin
  -- 1. exemplares.livro_id passa a bigint, ligado a livros.id.
  if (select data_type
        from information_schema.columns
       where table_schema = 'public' and table_name = 'exemplares'
         and column_name = 'livro_id') <> 'bigint' then
    if exists (select 1 from public.exemplares) then
      raise exception
        'exemplares já tem linhas com livro_id do tipo errado; falar com a equipa antes de continuar.';
    end if;
    alter table public.exemplares drop column livro_id;
    alter table public.exemplares
      add column livro_id bigint not null
        references public.livros (id) on delete cascade;
  end if;

  -- 2. autores ganha um `id` automático (1, 2, 3...).
  if not exists (select 1
                   from information_schema.columns
                  where table_schema = 'public' and table_name = 'autores'
                    and column_name = 'id') then
    alter table public.autores
      add column id bigint generated always as identity primary key;
  end if;

  -- 3. autores_livros liga-se a autores e a livros.
  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.autores_livros'::regclass
                    and confrelid = 'public.autores'::regclass) then
    alter table public.autores_livros
      add foreign key (autor_id) references public.autores (id)
        on delete cascade;
  end if;

  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.autores_livros'::regclass
                    and confrelid = 'public.livros'::regclass) then
    alter table public.autores_livros
      add foreign key (livro_id) references public.livros (id)
        on delete cascade;
  end if;
end $$;

-- Faz o Supabase reler a estrutura das tabelas, senão continua a ignorar as
-- ligações novas durante algum tempo.
notify pgrst, 'reload schema';
