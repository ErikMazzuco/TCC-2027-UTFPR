-- FitTrilha: esquema do banco online (#43).
--
-- O banco principal continua no aparelho (SQLite/Drift) e o app funciona sem
-- internet. Aqui fica a cópia online da conta, usada para entrar em outro
-- aparelho e como backup (decisão "local + online", #42).
--
-- Regras gerais:
-- - Cada linha pertence a um usuário do Supabase Auth (auth.users) e some
--   junto com ele (on delete cascade).
-- - RLS em todas as tabelas: cada pessoa só lê e grava os próprios dados.
--   O papel anônimo não recebe acesso nenhum.
-- - A junção de dados de dois aparelhos acontece aqui, em gatilhos, para não
--   depender de qual aparelho envia por último:
--   * progresso só cresce (lição e troféu não "desacontecem"; o quiz guarda o
--     melhor resultado);
--   * no perfil vale a edição mais recente (atualizado_em).

-- ---------------------------------------------------------------------------
-- Perfil
-- ---------------------------------------------------------------------------

create table public.perfis (
  usuario_id uuid primary key references auth.users (id) on delete cascade,
  nome text not null check (char_length(nome) between 1 and 80),
  -- Links por rede, ex.: {"instagram": "https://instagram.com/x"}. Ficam
  -- dentro do perfil porque são editados e sincronizados junto com ele.
  redes jsonb not null default '{}'::jsonb
    check (jsonb_typeof(redes) = 'object'),
  -- Caminho da foto no bucket "fotos" (nulo quando não há foto).
  foto_caminho text,
  consentimento_lgpd_em timestamptz,
  versao_privacidade text,
  atualizado_em timestamptz not null default now()
);

comment on table public.perfis is
  'Perfil da pessoa. Na junção de dois aparelhos vale a edição mais recente.';

create function public.perfil_manter_mais_recente()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- Edição mais antiga que a guardada (de um aparelho que ficou offline)
  -- não sobrescreve a mais nova.
  if new.atualizado_em < old.atualizado_em then
    return old;
  end if;
  return new;
end;
$$;

create trigger perfis_manter_mais_recente
before update on public.perfis
for each row execute function public.perfil_manter_mais_recente();

-- ---------------------------------------------------------------------------
-- Progresso
-- ---------------------------------------------------------------------------

create table public.licoes_concluidas (
  usuario_id uuid not null references auth.users (id) on delete cascade,
  licao text not null check (char_length(licao) between 1 and 80),
  concluida_em timestamptz not null default now(),
  primary key (usuario_id, licao)
);

create table public.conquistas_obtidas (
  usuario_id uuid not null references auth.users (id) on delete cascade,
  conquista text not null check (char_length(conquista) between 1 and 80),
  obtida_em timestamptz not null default now(),
  primary key (usuario_id, conquista)
);

-- Lição e troféu guardam a primeira data em que aconteceram.
create function public.manter_primeira_data()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_table_name = 'licoes_concluidas' then
    new.concluida_em := least(old.concluida_em, new.concluida_em);
  else
    new.obtida_em := least(old.obtida_em, new.obtida_em);
  end if;
  return new;
end;
$$;

create trigger licoes_manter_primeira_data
before update on public.licoes_concluidas
for each row execute function public.manter_primeira_data();

create trigger conquistas_manter_primeira_data
before update on public.conquistas_obtidas
for each row execute function public.manter_primeira_data();

create table public.resultados_quiz (
  usuario_id uuid not null references auth.users (id) on delete cascade,
  quiz text not null check (char_length(quiz) between 1 and 80),
  melhor_acertos integer not null check (melhor_acertos >= 0),
  total_perguntas integer not null check (total_perguntas > 0),
  tentativas integer not null check (tentativas >= 0),
  aprovado boolean not null,
  atualizado_em timestamptz not null default now(),
  primary key (usuario_id, quiz),
  check (melhor_acertos <= total_perguntas)
);

-- O quiz nunca regride: fica o melhor resultado, o maior número de
-- tentativas e a aprovação, se ela já aconteceu em algum aparelho.
create function public.quiz_manter_melhor()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.melhor_acertos := greatest(old.melhor_acertos, new.melhor_acertos);
  new.tentativas := greatest(old.tentativas, new.tentativas);
  new.aprovado := old.aprovado or new.aprovado;
  new.atualizado_em := greatest(old.atualizado_em, new.atualizado_em);
  return new;
end;
$$;

create trigger quiz_manter_melhor
before update on public.resultados_quiz
for each row execute function public.quiz_manter_melhor();

-- ---------------------------------------------------------------------------
-- Acesso: RLS e permissões
-- ---------------------------------------------------------------------------

alter table public.perfis enable row level security;
alter table public.licoes_concluidas enable row level security;
alter table public.conquistas_obtidas enable row level security;
alter table public.resultados_quiz enable row level security;

-- Sem exclusão pela API: o progresso não "desacontece", e a conta inteira é
-- apagada pela função excluir_minha_conta().
grant select, insert, update on
  public.perfis,
  public.licoes_concluidas,
  public.conquistas_obtidas,
  public.resultados_quiz
to authenticated;

revoke all on
  public.perfis,
  public.licoes_concluidas,
  public.conquistas_obtidas,
  public.resultados_quiz
from anon;

-- (select auth.uid()) é avaliado uma vez por consulta, não por linha.
create policy "dono le o proprio perfil" on public.perfis
  for select to authenticated using (usuario_id = (select auth.uid()));
create policy "dono cria o proprio perfil" on public.perfis
  for insert to authenticated with check (usuario_id = (select auth.uid()));
create policy "dono altera o proprio perfil" on public.perfis
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

create policy "dono le as proprias licoes" on public.licoes_concluidas
  for select to authenticated using (usuario_id = (select auth.uid()));
create policy "dono registra as proprias licoes" on public.licoes_concluidas
  for insert to authenticated with check (usuario_id = (select auth.uid()));
create policy "dono altera as proprias licoes" on public.licoes_concluidas
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

create policy "dono le os proprios trofeus" on public.conquistas_obtidas
  for select to authenticated using (usuario_id = (select auth.uid()));
create policy "dono registra os proprios trofeus" on public.conquistas_obtidas
  for insert to authenticated with check (usuario_id = (select auth.uid()));
create policy "dono altera os proprios trofeus" on public.conquistas_obtidas
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

create policy "dono le os proprios quizzes" on public.resultados_quiz
  for select to authenticated using (usuario_id = (select auth.uid()));
create policy "dono registra os proprios quizzes" on public.resultados_quiz
  for insert to authenticated with check (usuario_id = (select auth.uid()));
create policy "dono altera os proprios quizzes" on public.resultados_quiz
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Foto de perfil
-- ---------------------------------------------------------------------------

-- Bucket privado; cada pessoa usa só a pasta com o próprio id
-- (ex.: <uuid>/perfil.png). Até 1 MB, só PNG (o app já reduz e recorta).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', false, 1048576, array['image/png']);

create policy "dono le a propria foto" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'fotos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "dono envia a propria foto" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'fotos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "dono troca a propria foto" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'fotos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'fotos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "dono apaga a propria foto" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'fotos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- ---------------------------------------------------------------------------
-- Eliminação da conta (LGPD, Art. 18, VI)
-- ---------------------------------------------------------------------------

-- Apaga o usuário que chamou; as tabelas acima somem em cascata. A foto é
-- apagada antes pelo app, pela API de Storage (o Supabase não permite apagar
-- arquivos direto pela tabela storage.objects).
create function public.excluir_minha_conta()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  usuario uuid := auth.uid();
begin
  if usuario is null then
    raise exception 'É preciso estar conectado para excluir a conta.'
      using errcode = '42501';
  end if;
  delete from auth.users where id = usuario;
end;
$$;

revoke all on function public.excluir_minha_conta() from public, anon;
grant execute on function public.excluir_minha_conta() to authenticated;
