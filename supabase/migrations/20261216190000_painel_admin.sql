-- FitTrilha: painel do administrador (#48).
--
-- O administrador é marcado em auth.users.raw_app_meta_data
-- ({"papel": "admin"}), campo que o próprio usuário não consegue alterar
-- pela API. A marca chega ao app dentro do token de acesso
-- (app_metadata), depois de sair e entrar de novo.
--
-- Para marcar uma conta (no SQL Editor, trocando o e-mail):
--   update auth.users
--   set raw_app_meta_data =
--     coalesce(raw_app_meta_data, '{}'::jsonb) || '{"papel": "admin"}'::jsonb
--   where email = 'email-da-conta@exemplo.com';

-- Verdadeiro quando quem chama tem a marca de administrador no token.
create function public.eh_admin()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(
    ((select auth.jwt()) -> 'app_metadata' ->> 'papel') = 'admin',
    false
  );
$$;

revoke all on function public.eh_admin() from public, anon;
grant execute on function public.eh_admin() to authenticated;

-- Um registro por aluno (contas de administrador ficam de fora), só para o
-- administrador. Traz o necessário para o
-- acompanhamento (nome, e-mail, datas e progresso) e nada além: sem senha,
-- foto nem redes sociais (minimização, LGPD, Art. 6º, III). Nível e pontos
-- são calculados no app, com a mesma regra das telas dos alunos.
create function public.painel_alunos()
returns table (
  usuario_id uuid,
  nome text,
  email text,
  criado_em timestamptz,
  ultimo_acesso timestamptz,
  licoes jsonb,
  conquistas jsonb,
  quizzes jsonb
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  if not public.eh_admin() then
    raise exception 'Acesso restrito ao administrador.'
      using errcode = '42501';
  end if;

  return query
  select
    u.id,
    coalesce(p.nome, u.raw_user_meta_data ->> 'nome', split_part(u.email, '@', 1)),
    u.email::text,
    u.created_at,
    u.last_sign_in_at,
    coalesce(
      (select jsonb_object_agg(l.licao, l.concluida_em)
       from public.licoes_concluidas l
       where l.usuario_id = u.id),
      '{}'::jsonb
    ),
    coalesce(
      (select jsonb_object_agg(c.conquista, c.obtida_em)
       from public.conquistas_obtidas c
       where c.usuario_id = u.id),
      '{}'::jsonb
    ),
    coalesce(
      (select jsonb_agg(jsonb_build_object(
          'quiz', q.quiz,
          'melhor_acertos', q.melhor_acertos,
          'total_perguntas', q.total_perguntas,
          'tentativas', q.tentativas,
          'aprovado', q.aprovado,
          'atualizado_em', q.atualizado_em))
       from public.resultados_quiz q
       where q.usuario_id = u.id),
      '[]'::jsonb
    )
  from auth.users u
  left join public.perfis p on p.usuario_id = u.id
  where coalesce(u.raw_app_meta_data ->> 'papel', '') <> 'admin'
  order by lower(coalesce(p.nome, u.email));
end;
$$;

revoke all on function public.painel_alunos() from public, anon;
grant execute on function public.painel_alunos() to authenticated;
