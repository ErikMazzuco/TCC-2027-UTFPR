import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../dominio/nuvem.dart';
import '../dominio/quiz.dart';
import 'banco/banco.dart';

/// Situação da cópia online da conta conectada, para mostrar na tela.
enum EstadoSincronizacao {
  /// App gerado sem a conta online: tudo fica só no aparelho.
  desligada,

  /// Conta criada antes da conta online; vai para a nuvem no próximo login
  /// com internet.
  soNesteAparelho,
  sincronizando,
  sincronizada,
  semInternet,

  /// A sessão online acabou: é preciso sair e entrar de novo.
  entrarDeNovo,
  falhou,
}

/// Mantém o banco do aparelho e a conta online iguais (#45).
///
/// O aparelho continua o principal: sem internet nada trava, e as mudanças
/// esperam a próxima sincronização. A cada rodada, baixa o que está online,
/// junta com o local (progresso só cresce; no perfil vale o mais recente) e
/// envia o que a nuvem ainda não tem. Roda ao entrar, ao abrir o app, ao
/// voltar para ele e logo depois de cada mudança local.
class SincronizacaoRepositorio {
  SincronizacaoRepositorio(
    this._banco,
    this._nuvem, {
    this._esperaAposMudanca = const Duration(seconds: 2),
  }) {
    _mudancasLocais = _banco
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _banco.usuarios,
            _banco.redesSociais,
            _banco.licoesConcluidas,
            _banco.conquistasObtidas,
            _banco.resultadosQuiz,
          ]),
        )
        .listen((_) => _aoMudarLocal());
  }

  final Banco _banco;
  final ServicoNuvem _nuvem;
  final Duration _esperaAposMudanca;
  late final StreamSubscription<void> _mudancasLocais;

  final estado = ValueNotifier(EstadoSincronizacao.desligada);

  /// Aumenta quando dados vindos da nuvem mudaram o que está no aparelho,
  /// para a tela recarregar.
  final dadosRecebidos = ValueNotifier(0);

  Future<void>? _rodada;
  bool _repetir = false;
  bool _gravandoDaNuvem = false;
  Timer? _espera;

  /// Sincroniza a conta conectada. Chamadas durante uma rodada ganham mais
  /// uma rodada logo depois, em vez de rodar em paralelo.
  Future<void> sincronizar() {
    if (_rodada case final emAndamento?) {
      _repetir = true;
      return emAndamento;
    }
    return _rodada = _rodadas().whenComplete(() => _rodada = null);
  }

  void dispose() {
    _espera?.cancel();
    unawaited(_mudancasLocais.cancel());
    estado.dispose();
    dadosRecebidos.dispose();
  }

  void _aoMudarLocal() {
    if (_gravandoDaNuvem) return;
    _espera?.cancel();
    _espera = Timer(_esperaAposMudanca, sincronizar);
  }

  Future<void> _rodadas() async {
    do {
      _repetir = false;
      await _umaRodada();
    } while (_repetir);
  }

  Future<void> _umaRodada() async {
    final usuario = await _usuarioConectado();
    if (usuario == null) return;
    if (!_nuvem.ativa) {
      estado.value = EstadoSincronizacao.desligada;
      return;
    }
    final idNuvem = usuario.idNuvem;
    if (idNuvem == null) {
      estado.value = EstadoSincronizacao.soNesteAparelho;
      return;
    }
    if (_nuvem.usuarioConectado != idNuvem) {
      estado.value = EstadoSincronizacao.entrarDeNovo;
      return;
    }

    estado.value = EstadoSincronizacao.sincronizando;
    try {
      final remoto = await _nuvem.baixar(idNuvem);
      final recebeu = await _gravandoNuvem(() => _juntar(usuario.id, remoto));

      // Quem chegou pelo Google (#61) ainda vai ler o Aviso de Privacidade:
      // nada sai do aparelho antes do consentimento.
      if ((await _usuario(usuario.id)).consentimentoLgpdEm != null) {
        final local = await _progresso(usuario.id);
        final falta = local.diferencaPara(remoto.progresso);
        if (!falta.vazio) await _nuvem.enviarProgresso(idNuvem, falta);
        await _enviarPerfilSePreciso(usuario.id, idNuvem);
      }

      if (recebeu) dadosRecebidos.value++;
      estado.value = EstadoSincronizacao.sincronizada;
    } on SemInternet {
      estado.value = EstadoSincronizacao.semInternet;
    } on SemSessao {
      estado.value = EstadoSincronizacao.entrarDeNovo;
    } on Exception catch (erro) {
      debugPrint('Sincronização falhou: $erro');
      estado.value = EstadoSincronizacao.falhou;
    }
  }

  /// Junta o que veio da nuvem ao banco do aparelho. Devolve verdadeiro se
  /// algo mudou aqui.
  Future<bool> _juntar(int contaId, RetratoConta remoto) {
    return _banco.transaction(() async {
      final local = await _progresso(contaId);
      final novo = local.juntar(remoto.progresso).diferencaPara(local);
      for (final MapEntry(:key, :value) in novo.licoes.entries) {
        await _banco
            .into(_banco.licoesConcluidas)
            .insertOnConflictUpdate(
              LicoesConcluidasCompanion.insert(
                usuarioId: contaId,
                licao: key,
                concluidaEm: Value(value),
              ),
            );
      }
      for (final MapEntry(:key, :value) in novo.conquistas.entries) {
        await _banco
            .into(_banco.conquistasObtidas)
            .insertOnConflictUpdate(
              ConquistasObtidasCompanion.insert(
                usuarioId: contaId,
                conquista: key,
                obtidaEm: Value(value),
              ),
            );
      }
      for (final r in novo.quizzes.values) {
        await _banco
            .into(_banco.resultadosQuiz)
            .insertOnConflictUpdate(
              ResultadosQuizCompanion.insert(
                usuarioId: contaId,
                quiz: r.quizId,
                melhorAcertos: r.melhorAcertos,
                totalPerguntas: r.totalPerguntas,
                tentativas: r.tentativas,
                aprovado: r.aprovado,
                atualizadoEm: Value(r.atualizadoEm),
              ),
            );
      }

      final perfilNovo = await _aplicarPerfilSeMaisRecente(
        contaId,
        remoto.perfil,
      );
      return !novo.vazio || perfilNovo;
    });
  }

  Future<bool> _aplicarPerfilSeMaisRecente(
    int contaId,
    PerfilNuvem? remoto,
  ) async {
    if (remoto == null) return false;
    final usuario = await _usuario(contaId);
    final local = usuario.perfilAtualizadoEm ?? usuario.criadoEm;
    if (!remoto.atualizadoEm.isAfter(aoSegundo(local))) return false;

    await (_banco.update(
      _banco.usuarios,
    )..where((u) => u.id.equals(contaId))).write(
      UsuariosCompanion(
        nome: Value(remoto.nome),
        foto: Value(remoto.foto),
        consentimentoLgpdEm: Value(remoto.consentimentoLgpdEm),
        versaoPrivacidade: Value(remoto.versaoPrivacidade),
        perfilAtualizadoEm: Value(remoto.atualizadoEm),
        perfilEnviadoEm: Value(remoto.atualizadoEm),
      ),
    );
    await (_banco.delete(
      _banco.redesSociais,
    )..where((r) => r.usuarioId.equals(contaId))).go();
    for (final MapEntry(key: rede, value: link) in remoto.redes.entries) {
      await _banco
          .into(_banco.redesSociais)
          .insert(
            RedesSociaisCompanion.insert(
              usuarioId: contaId,
              rede: rede,
              link: link,
            ),
          );
    }
    return true;
  }

  Future<void> _enviarPerfilSePreciso(int contaId, String idNuvem) async {
    final usuario = await _usuario(contaId);
    final atualizadoEm = aoSegundo(
      usuario.perfilAtualizadoEm ?? usuario.criadoEm,
    );
    if (usuario.perfilEnviadoEm == atualizadoEm) return;

    final redes = await (_banco.select(
      _banco.redesSociais,
    )..where((r) => r.usuarioId.equals(contaId))).get();
    await _nuvem.enviarPerfil(
      idNuvem,
      PerfilNuvem(
        nome: usuario.nome,
        redes: {for (final r in redes) r.rede: r.link},
        foto: usuario.foto,
        consentimentoLgpdEm: usuario.consentimentoLgpdEm,
        versaoPrivacidade: usuario.versaoPrivacidade,
        atualizadoEm: atualizadoEm,
      ),
    );
    await _gravandoNuvem(
      () => (_banco.update(_banco.usuarios)..where((u) => u.id.equals(contaId)))
          .write(UsuariosCompanion(perfilEnviadoEm: Value(atualizadoEm))),
    );
  }

  /// Gravações que vêm da própria sincronização não disparam outra rodada.
  Future<T> _gravandoNuvem<T>(Future<T> Function() gravar) async {
    _gravandoDaNuvem = true;
    try {
      final resultado = await gravar();
      // O aviso de tabela alterada chega depois do fim da transação.
      await Future<void>.delayed(Duration.zero);
      return resultado;
    } finally {
      _gravandoDaNuvem = false;
    }
  }

  Future<ProgressoNuvem> _progresso(int contaId) async {
    final (licoes, conquistas, quizzes) = await (
      (_banco.select(
        _banco.licoesConcluidas,
      )..where((l) => l.usuarioId.equals(contaId))).get(),
      (_banco.select(
        _banco.conquistasObtidas,
      )..where((c) => c.usuarioId.equals(contaId))).get(),
      (_banco.select(
        _banco.resultadosQuiz,
      )..where((r) => r.usuarioId.equals(contaId))).get(),
    ).wait;
    return ProgressoNuvem(
      licoes: {for (final l in licoes) l.licao: aoSegundo(l.concluidaEm)},
      conquistas: {
        for (final c in conquistas) c.conquista: aoSegundo(c.obtidaEm),
      },
      quizzes: {
        for (final r in quizzes)
          r.quiz: ResultadoQuiz(
            quizId: r.quiz,
            melhorAcertos: r.melhorAcertos,
            totalPerguntas: r.totalPerguntas,
            tentativas: r.tentativas,
            aprovado: r.aprovado,
            atualizadoEm: aoSegundo(r.atualizadoEm),
          ),
      },
    );
  }

  Future<LinhaUsuario> _usuario(int contaId) => (_banco.select(
    _banco.usuarios,
  )..where((u) => u.id.equals(contaId))).getSingle();

  Future<LinhaUsuario?> _usuarioConectado() async {
    final consulta = _banco.select(_banco.sessoes).join([
      innerJoin(
        _banco.usuarios,
        _banco.usuarios.id.equalsExp(_banco.sessoes.usuarioId),
      ),
    ]);
    return (await consulta.getSingleOrNull())?.readTable(_banco.usuarios);
  }
}
