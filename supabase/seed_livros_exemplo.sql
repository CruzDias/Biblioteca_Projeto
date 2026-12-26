-- SÓ PARA TESTES: alguns livros de exemplo para ver as sugestões (RF-04).
--
-- Não é uma migration: não faz parte da base de dados "a sério". Corre-se uma
-- vez no SQL Editor do Supabase, DEPOIS de 20261220000000_wp1_sugestoes.sql
-- e de 20261221000000_corrigir_ligacoes_catalogo.sql.
-- É repetível. Todos os ISBN começam por TESTE-, para se apagarem facilmente
-- (ver o fim do ficheiro).
--
-- Assume que as colunas são as do shema.sql: livros(isbn, titulo, sinopse,
-- genero, idioma), autores(nome, nacionalidade), exemplares(livro_id, estado).
-- Se der erro de coluna, diz-me qual.

insert into public.livros (isbn, titulo, genero, idioma) values
  ('TESTE-001', 'Os Maias',                 'Romance',           'Português'),
  ('TESTE-002', 'O Crime do Padre Amaro',   'Romance',           'Português'),
  ('TESTE-003', 'Assassinato no Expresso do Oriente', 'Policial', 'Português'),
  ('TESTE-004', 'Mensagem',                 'Poesia',            'Português'),
  ('TESTE-005', 'Fundação',                 'Ficção científica', 'Português'),
  ('TESTE-006', 'Memórias Póstumas de Brás Cubas', 'Romance',    'Português')
on conflict (isbn) do nothing;

-- `not exists` em vez de `on conflict`: a tabela `autores` não tem nenhuma
-- restrição de unicidade no nome, por isso só assim não se repetem autores.
insert into public.autores (nome, nacionalidade)
select v.nome, v.nacionalidade
  from (values
    ('Eça de Queirós',   'Portuguesa (teste)'),
    ('Agatha Christie',  'Britânica (teste)'),
    ('Fernando Pessoa',  'Portuguesa, poeta (teste)'),
    ('Isaac Asimov',     'Americana (teste)'),
    ('Machado de Assis', 'Brasileira (teste)')
  ) as v(nome, nacionalidade)
 where not exists (select 1 from public.autores a where a.nome = v.nome);

-- Liga cada livro ao seu autor, pelo nome e pelo ISBN.
insert into public.autores_livros (autor_id, livro_id)
select a.id, l.id
  from (values
    ('Eça de Queirós',   'TESTE-001'),
    ('Eça de Queirós',   'TESTE-002'),
    ('Agatha Christie',  'TESTE-003'),
    ('Fernando Pessoa',  'TESTE-004'),
    ('Isaac Asimov',     'TESTE-005'),
    ('Machado de Assis', 'TESTE-006')
  ) as v(autor, isbn)
  join public.autores a on a.nome = v.autor
  join public.livros l on l.isbn = v.isbn
 where not exists (select 1 from public.autores_livros x
                    where x.autor_id = a.id and x.livro_id = l.id);

-- Exemplares livres só para alguns livros. Os outros ficam sem exemplares, para
-- veres a etiqueta "Sem exemplares livres".
insert into public.exemplares (livro_id, estado)
select l.id, 'disponivel'
  from public.livros l
 where l.isbn in ('TESTE-001', 'TESTE-003', 'TESTE-004')
   and not exists (select 1 from public.exemplares e where e.livro_id = l.id);

-- Para apagar tudo isto depois, por esta ordem:
--   delete from public.exemplares where livro_id in (select id from public.livros where isbn like 'TESTE-%');
--   delete from public.autores_livros where livro_id in (select id from public.livros where isbn like 'TESTE-%');
--   delete from public.livros where isbn like 'TESTE-%';
--   delete from public.autores where nacionalidade like '%(teste)';
