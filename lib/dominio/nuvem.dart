import 'dart:math';
import 'dart:typed_data';

import 'conquista.dart';
import 'painel.dart';
import 'quiz.dart';
import 'rede_social.dart';

/// Conta online (#44, #45): o banco do aparelho continua o principal e o app
/// funciona sem internet; a nuvem guarda uma cópia para entrar em outro
/// aparelho e como backup.
///
/// A implementação real usa o Supabase (`dados/nuvem/`); os testes usam uma
/// falsa, sem rede.
abstract interface class ServicoNuvem {
  /// Falso quando o app foi gerado sem a configuração da nuvem: aí tudo
  /// funciona só no aparelho, como antes.
  bool get ativa;

  /// Identificador do usuário com sessão aberta na nuvem, ou nulo.
  String? get usuarioConectado;

  /// Cria a conta e devolve o identificador do usuário. Lança
  /// [EmailNaoConfirmado] quando falta digitar o código enviado por e-mail.
  Future<String> criarConta({
    required String nome,
    required String email,
    required String senha,
  });

  /// Confere e-mail e senha e devolve o identificador do usuário.
  Future<String> entrar({required String email, required String senha});

  /// Confirma o cadastro com o código do e-mail, abre a sessão e deixa valendo
  /// a [senha] digitada agora. Devolve o identificador do usuário.
  Future<String> confirmarEmail({
    required String email,
    required String senha,
    required String codigo,
  });

  Future<void> reenviarConfirmacao(String email);

  /// Envia o código para criar uma senha nova. Não diz se o e-mail tem conta,
  /// para não revelar a estranhos quem usa o app.
  Future<void> enviarCodigoSenha(String email);

  /// Confere o código de [enviarCodigoSenha] e abre a sessão que permite
  /// [trocarSenha].
  Future<void> confirmarCodigoSenha({
    required String email,
    required String codigo,
  });

  /// Troca a senha de quem está com a sessão aberta e devolve o identificador
  /// do usuário.
  Future<String> trocarSenha(String senha);

  /// A entrada pelo Google (#61) está ligada na conta online e funciona nesta
  /// plataforma. Sem internet, falso.
  Future<bool> googleLigado();

  /// Abre a página do Google, para a pessoa escolher a conta. No navegador,
  /// ela troca a página do app, que abre de novo na volta.
  Future<void> abrirGoogle();

  /// Avisa que alguém voltou da página do Google e falta
  /// [receberVoltaDoGoogle].
  Stream<void> get voltasDoGoogle;

  /// Quem voltou da página do Google com a sessão aberta. Cada volta é
  /// entregue uma vez só: nulo quando não há nenhuma. Lança [FalhaNuvem] se a
  /// pessoa desistiu ou se a entrada não deu certo.
  Future<UsuarioNuvem?> receberVoltaDoGoogle();

  Future<void> sair();

  Future<RetratoConta> baixar(String usuario);

  Future<void> enviarPerfil(String usuario, PerfilNuvem perfil);

  Future<void> enviarProgresso(String usuario, ProgressoNuvem progresso);

  /// Apaga a conta, os dados e a foto na nuvem (LGPD, Art. 18, VI).
  Future<void> excluirConta(String usuario);

  /// Verdadeiro quando a sessão é de uma conta marcada como administrador no
  /// servidor (#48). Só decide o que a tela mostra: quem protege os dados é
  /// o banco online.
  bool get administrador;

  /// Alunos e progresso, para o painel. Só o administrador recebe.
  Future<List<AlunoPainel>> alunos();
}

/// Usuário da conta online.
typedef UsuarioNuvem = ({String id, String email});

/// Motivo de uma operação na nuvem não ter dado certo.
sealed class FalhaNuvem implements Exception {
  const FalhaNuvem();
}

/// Sem conexão (ou o servidor não respondeu).
class SemInternet extends FalhaNuvem {
  const SemInternet();
}

/// E-mail ou senha não conferem (a nuvem não diz qual dos dois).
class CredenciaisInvalidas extends FalhaNuvem {
  const CredenciaisInvalidas();
}

/// Falta confirmar o e-mail com o código enviado.
class EmailNaoConfirmado extends FalhaNuvem {
  const EmailNaoConfirmado({this.codigoEnviado = false});

  /// Verdadeiro quando um código acabou de ser enviado.
  final bool codigoEnviado;
}

/// Código errado, vencido ou já usado (a nuvem não diz qual).
class CodigoInvalido extends FalhaNuvem {
  const CodigoInvalido();
}

class EmailJaCadastrado extends FalhaNuvem {
  const EmailJaCadastrado();
}

/// A sessão na nuvem acabou ou é de outra pessoa: é preciso entrar de novo.
class SemSessao extends FalhaNuvem {
  const SemSessao();
}

/// A nuvem recusou por um motivo que a pessoa pode entender.
class RecusaNuvem extends FalhaNuvem {
  const RecusaNuvem(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Perfil como fica na nuvem. Na junção de dois aparelhos vale o mais recente
/// ([atualizadoEm]).
class PerfilNuvem {
  const PerfilNuvem({
    required this.nome,
    required this.redes,
    required this.foto,
    required this.consentimentoLgpdEm,
    required this.versaoPrivacidade,
    required this.atualizadoEm,
  });

  final String nome;
  final Map<RedeSocial, String> redes;
  final Uint8List? foto;
  final DateTime? consentimentoLgpdEm;
  final String? versaoPrivacidade;
  final DateTime atualizadoEm;
}

/// Progresso como fica na nuvem: lições e troféus com a data da primeira vez
/// e o resultado consolidado de cada quiz.
class ProgressoNuvem {
  const ProgressoNuvem({
    this.licoes = const {},
    this.conquistas = const {},
    this.quizzes = const {},
  });

  final Map<String, DateTime> licoes;
  final Map<Conquista, DateTime> conquistas;
  final Map<String, ResultadoQuiz> quizzes;

  bool get vazio => licoes.isEmpty && conquistas.isEmpty && quizzes.isEmpty;

  /// Junta dois aparelhos sem nunca regredir: lição e troféu valem se
  /// aconteceram em qualquer um (com a data mais antiga) e o quiz fica com o
  /// melhor resultado. A mesma regra roda nos gatilhos do banco online.
  ProgressoNuvem juntar(ProgressoNuvem outro) => ProgressoNuvem(
    licoes: _juntarDatas(licoes, outro.licoes),
    conquistas: _juntarDatas(conquistas, outro.conquistas),
    quizzes: {
      for (final id in {...quizzes.keys, ...outro.quizzes.keys})
        id: switch ((quizzes[id], outro.quizzes[id])) {
          (final a?, final b?) => juntarResultados(a, b),
          (final a?, null) => a,
          (null, final b?) => b,
          (null, null) => throw StateError('inalcançável'),
        },
    },
  );

  /// O que este progresso tem a mais ou melhor que [outro]: é o que falta
  /// enviar para ele.
  ProgressoNuvem diferencaPara(ProgressoNuvem outro) => ProgressoNuvem(
    licoes: {
      for (final MapEntry(:key, :value) in licoes.entries)
        if (outro.licoes[key] != value) key: value,
    },
    conquistas: {
      for (final MapEntry(:key, :value) in conquistas.entries)
        if (outro.conquistas[key] != value) key: value,
    },
    quizzes: {
      for (final MapEntry(:key, :value) in quizzes.entries)
        if (!mesmoResultado(outro.quizzes[key], value)) key: value,
    },
  );
}

/// Perfil e progresso de uma conta.
class RetratoConta {
  const RetratoConta({
    this.perfil,
    this.progresso = const ProgressoNuvem(),
    this.nomeCadastro,
  });

  /// Nulo quando a conta ainda não enviou o perfil.
  final PerfilNuvem? perfil;
  final ProgressoNuvem progresso;

  /// Nome digitado ao criar a conta ou informado pelo Google, para quando
  /// ainda não há perfil.
  final String? nomeCadastro;
}

Map<K, DateTime> _juntarDatas<K>(Map<K, DateTime> a, Map<K, DateTime> b) => {
  for (final chave in {...a.keys, ...b.keys})
    chave: switch ((a[chave], b[chave])) {
      (final x?, final y?) => x.isBefore(y) ? x : y,
      (final x?, null) => x,
      (null, final y?) => y,
      (null, null) => throw StateError('inalcançável'),
    },
};

/// Melhor resultado, mais tentativas e aprovação se já houve em algum lugar.
ResultadoQuiz juntarResultados(ResultadoQuiz a, ResultadoQuiz b) =>
    ResultadoQuiz(
      quizId: a.quizId,
      melhorAcertos: max(a.melhorAcertos, b.melhorAcertos),
      totalPerguntas: max(a.totalPerguntas, b.totalPerguntas),
      tentativas: max(a.tentativas, b.tentativas),
      aprovado: a.aprovado || b.aprovado,
      atualizadoEm: a.atualizadoEm.isAfter(b.atualizadoEm)
          ? a.atualizadoEm
          : b.atualizadoEm,
    );

bool mesmoResultado(ResultadoQuiz? a, ResultadoQuiz b) =>
    a != null &&
    a.melhorAcertos == b.melhorAcertos &&
    a.totalPerguntas == b.totalPerguntas &&
    a.tentativas == b.tentativas &&
    a.aprovado == b.aprovado &&
    a.atualizadoEm == b.atualizadoEm;

/// O banco do aparelho guarda datas em segundos; a nuvem, em microssegundos.
/// Comparar sempre no mesmo passo evita ver diferença onde não há.
DateTime aoSegundo(DateTime data) => DateTime.fromMillisecondsSinceEpoch(
  data.millisecondsSinceEpoch ~/ 1000 * 1000,
);
