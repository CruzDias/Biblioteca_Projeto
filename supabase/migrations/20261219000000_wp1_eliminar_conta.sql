-- WP#1 — RF-05: o leitor elimina a sua conta (NF-L01, NF-L02).
--
-- Correr no SQL Editor DEPOIS de 20261218000000_wp1_perfil.sql.
-- Repetível.
--
-- PARA ESTUDAR: a app só tem a chave pública, que não permite apagar contas.
-- Por isso criamos uma FUNÇÃO na base de dados com `security definer`: corre
-- com as permissões de quem a criou, mas só faz o que está aqui escrito, e
-- apenas sobre quem a chama (`auth.uid()`). Não recebe nenhum id como
-- argumento, para ninguém conseguir apagar a conta de outra pessoa.
--
-- Decisão (a confirmar com o cliente): a linha em `pessoas` não é apagada,
-- é ANONIMIZADA. Assim o histórico de empréstimos continua a ter a quem se
-- ligar, sem se saber quem era. Quando existirem empréstimos e multas,
-- decidir se os pendentes impedem a eliminação.

create or replace function public.eliminar_a_minha_conta()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  conta uuid := auth.uid();
begin
  -- 1. Apagar os dados pessoais. `auth_id = null` tem de vir ANTES de apagar
  --    a conta: a chave estrangeira tem `on delete cascade` e, sem isto, a
  --    linha inteira seria apagada.
  update public.pessoas
     set nome = 'Leitor eliminado',
         email = 'eliminado-' || id || '@eliminado.invalid',
         telemovel = null,
         morada = null,
         foto = null,
         interesses = null,
         numero_leitor = null,
         tipo = 'leitor',
         auth_id = null
   where auth_id = conta
     and tipo::text = 'leitor';

  -- `found` é falso se o update não mexeu em nenhuma linha.
  if not found then
    raise exception 'Só um leitor com sessão iniciada pode eliminar a conta.';
  end if;

  -- 2. Apagar a conta de autenticação: deixa de ser possível entrar.
  delete from auth.users where id = conta;
end;
$$;

-- Por omissão qualquer um pode chamar uma função; limitamos a quem tem sessão.
revoke execute on function public.eliminar_a_minha_conta() from public, anon;
grant execute on function public.eliminar_a_minha_conta() to authenticated;

-- A pessoa pode apagar as fotografias da sua própria pasta.
drop policy if exists fotos_delete_own on storage.objects;
create policy fotos_delete_own on storage.objects
  for delete to authenticated
  using (bucket_id = 'fotos'
    and (storage.foldername(name))[1] = auth.uid()::text);

-- Os leitores eliminados não têm `auth_id` nem número, e não devem aparecer
-- na pesquisa do bibliotecário (a app filtra pelo email terminado em
-- '@eliminado.invalid').
