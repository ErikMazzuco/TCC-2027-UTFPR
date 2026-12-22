-- Conferência do esquema online (#43). Só lê o banco: não muda nada.
-- Rode no SQL Editor do Supabase. Todas as linhas devem dizer "ok".

with tabelas(nome) as (
  values ('perfis'), ('licoes_concluidas'), ('conquistas_obtidas'),
         ('resultados_quiz')
),
regras as (
  select p.schemaname, p.tablename, p.cmd,
         p.roles = '{authenticated}'::name[]
         and (p.cmd = 'INSERT' or p.qual like '%auth.uid()%')
         and (p.cmd not in ('INSERT', 'UPDATE')
              or p.with_check like '%auth.uid()%') as so_o_dono
  from pg_policies p
),
itens(ordem, item, certo) as (
  select 1, 'RLS ligada em ' || t.nome,
         coalesce((select c.relrowsecurity from pg_class c
                   where c.oid = to_regclass('public.' || t.nome)), false)
  from tabelas t
  union all
  select 2, 'Só o dono lê e grava em ' || t.nome,
         (select count(*) = 3 and coalesce(bool_and(r.so_o_dono), false)
          from regras r
          where r.schemaname = 'public' and r.tablename = t.nome)
  from tabelas t
  union all
  select 3, 'Anônimo sem acesso a ' || t.nome,
         not exists (
           select 1 from information_schema.role_table_grants g
           where g.table_schema = 'public' and g.table_name = t.nome
             and g.grantee in ('anon', 'PUBLIC'))
  from tabelas t
  union all
  select 4, 'Excluir a conta apaga ' || t.nome,
         exists (
           select 1 from pg_constraint k
           where k.conrelid = to_regclass('public.' || t.nome)
             and k.confrelid = to_regclass('auth.users')
             and k.contype = 'f' and k.confdeltype = 'c')
  from tabelas t
  union all
  select 5, 'Gatilho de junção em ' || t.nome,
         exists (
           select 1 from pg_trigger g
           where g.tgrelid = to_regclass('public.' || t.nome)
             and not g.tgisinternal and g.tgenabled <> 'D')
  from tabelas t
  union all
  select 6, 'Bucket de fotos privado, só PNG, até 1 MB',
         exists (
           select 1 from storage.buckets b
           where b.id = 'fotos' and not b.public
             and b.file_size_limit = 1048576
             and b.allowed_mime_types = array['image/png'])
  union all
  select 7, 'Cada pessoa só acessa a própria foto',
         (select count(*) = 4 and coalesce(bool_and(r.so_o_dono), false)
          from regras r
          where r.schemaname = 'storage' and r.tablename = 'objects')
  union all
  select 8, 'Excluir conta exige estar conectado',
         coalesce((
           select not has_function_privilege('anon', f.oid, 'execute')
                  and has_function_privilege('authenticated', f.oid, 'execute')
           from pg_proc f
           where f.oid = to_regprocedure('public.excluir_minha_conta()')
         ), false)
  union all
  select 9, 'Nenhuma tabela pública sem RLS',
         not exists (
           select 1 from pg_class c
           where c.relnamespace = 'public'::regnamespace
             and c.relkind = 'r' and not c.relrowsecurity)
)
select item, case when certo then 'ok' else 'FALHOU' end as situacao
from itens
order by certo, ordem, item;
