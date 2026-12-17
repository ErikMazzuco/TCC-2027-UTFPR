import 'package:material_ui/material_ui.dart';

import '../dados/sincronizacao_repositorio.dart';
import 'tema.dart';

/// Disponibiliza a sincronização com a conta online para as telas, sem
/// precisar passá-la de construtor em construtor.
class EscopoSincronizacao extends InheritedWidget {
  const EscopoSincronizacao({
    super.key,
    required this.sincronizacao,
    required super.child,
  });

  final SincronizacaoRepositorio sincronizacao;

  /// Nulo quando o app roda sem a camada de sincronização (testes).
  static SincronizacaoRepositorio? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<EscopoSincronizacao>()
      ?.sincronizacao;

  @override
  bool updateShouldNotify(EscopoSincronizacao antigo) =>
      sincronizacao != antigo.sincronizacao;
}

/// Linha do perfil que diz se o progresso está salvo na conta online. Tocar
/// tenta sincronizar de novo.
class LinhaSincronizacao extends StatelessWidget {
  const LinhaSincronizacao({super.key});

  @override
  Widget build(BuildContext context) {
    final sincronizacao = EscopoSincronizacao.maybeOf(context);
    if (sincronizacao == null) return const SizedBox.shrink();
    return ValueListenableBuilder(
      valueListenable: sincronizacao.estado,
      builder: (context, estado, _) {
        if (estado == EstadoSincronizacao.desligada) {
          return const SizedBox.shrink();
        }
        final (icone, titulo, detalhe) = _descrever(estado);
        final rodando = estado == EstadoSincronizacao.sincronizando;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: rodando
              ? const SizedBox.square(
                  dimension: 24,
                  child: Padding(
                    padding: EdgeInsets.all(2),
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              : Icon(icone, color: context.cores.destaque),
          title: Text(titulo),
          subtitle: Text(detalhe),
          trailing: rodando ? null : const Icon(Icons.refresh),
          onTap: rodando ? null : sincronizacao.sincronizar,
        );
      },
    );
  }

  static (IconData, String, String) _descrever(EstadoSincronizacao estado) =>
      switch (estado) {
        EstadoSincronizacao.sincronizada => (
          Icons.cloud_done_outlined,
          'Conta online sincronizada',
          'Seu progresso está salvo e aparece em qualquer aparelho.',
        ),
        EstadoSincronizacao.sincronizando => (
          Icons.cloud_sync_outlined,
          'Sincronizando…',
          'Enviando e recebendo seu progresso.',
        ),
        EstadoSincronizacao.semInternet => (
          Icons.cloud_off_outlined,
          'Sem internet',
          'Seu progresso fica salvo aqui e sincroniza quando a conexão '
              'voltar.',
        ),
        EstadoSincronizacao.soNesteAparelho => (
          Icons.phonelink_lock_outlined,
          'Conta só neste aparelho',
          'Saia e entre de novo com internet para levar sua conta para a '
              'conta online.',
        ),
        EstadoSincronizacao.entrarDeNovo => (
          Icons.login,
          'Entre de novo para sincronizar',
          'Sua sessão online terminou. Saia e entre com internet.',
        ),
        EstadoSincronizacao.falhou => (
          Icons.sync_problem_outlined,
          'Não foi possível sincronizar agora',
          'Toque para tentar de novo.',
        ),
        EstadoSincronizacao.desligada => (Icons.cloud_off_outlined, '', ''),
      };
}
