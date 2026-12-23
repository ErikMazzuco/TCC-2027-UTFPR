-- FitTrilha: painel do administrador só com e-mails confirmados (#47).
--
-- Com a confirmação de e-mail ligada, um cadastro com o endereço errado fica
-- guardado sem dono comprovado. Ele não pode aparecer como aluno. A única
-- mudança na função é o filtro por email_confirmed_at; as permissões dela
-- continuam as mesmas.
create or replace function public.painel_alunos()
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
    and u.email_confirmed_at is not null
  order by lower(coalesce(p.nome, u.email));
end;
$$;
