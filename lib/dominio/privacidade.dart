import 'dart:convert';

import 'conquista.dart';
import 'conta.dart';
import 'quiz.dart';

/// Versão vigente do Aviso de Privacidade registrado no consentimento (LGPD).
const versaoAvisoPrivacidade = '2.3 (2026)';

extension ConsentimentoConta on Conta {
  /// Falta o consentimento quando ele nunca foi registrado (contas anteriores à
  /// versão 5 do banco) ou foi dado a outra versão do Aviso de Privacidade.
  bool get consentimentoPendente =>
      consentimentoLgpdEm == null ||
      versaoPrivacidade != versaoAvisoPrivacidade;
}

/// Seção estruturada do Aviso de Privacidade em linguagem clara (Art. 6º LGPD).
class SecaoPrivacidade {
  const SecaoPrivacidade({required this.titulo, required this.conteudo});

  final String titulo;
  final String conteudo;
}

/// Conteúdo do Aviso de Privacidade adequado à Lei nº 13.709/2018 (LGPD).
///
/// Versão 2.0: conta online no Supabase (#46). Versão 2.1: acompanhamento
/// pelo responsável pelo TCC no painel do administrador (#48). Versão 2.2:
/// códigos por e-mail para confirmar a conta e trocar a senha (#47). Versão
/// 2.3: entrada com o Google (#61). Mudar o texto de forma relevante exige nova
/// versão, para todos consentirem de novo.
const secoesPrivacidadeLgpd = <SecaoPrivacidade>[
  SecaoPrivacidade(
    titulo: '1. Finalidade e contexto acadêmico',
    conteudo:
        'O FitTrilha é um protótipo educacional gamificado desenvolvido como '
        'Trabalho de Conclusão de Curso (TCC) em Ciência da Computação na '
        'UTFPR — Câmpus Medianeira. Seu propósito é exclusivamente apoiar o '
        'aprendizado introdutório de conceitos fitness, sem substituir '
        'orientação individual de profissionais habilitados.',
  ),
  SecaoPrivacidade(
    titulo: '2. Dados pessoais tratados e finalidade (Art. 6º)',
    conteudo:
        '• Nome: exibir sua saudação e identificar seu perfil no aplicativo.\n'
        '• E-mail: identificar sua conta para entrada no aplicativo e '
        'enviar os códigos para confirmar o cadastro ou criar uma senha nova. '
        'Não enviamos propaganda.\n'
        '• Senha: nunca é armazenada em texto puro. No aparelho guardamos '
        'apenas um hash criptográfico com sal aleatório (Argon2id ou PBKDF2), '
        'para você entrar sem internet; na conta online, quem confere a senha '
        'é o Supabase, que também guarda só um hash.\n'
        '• Entrada com o Google (opcional): se você escolher entrar assim, o '
        'Google informa seu nome, seu e-mail, o endereço da sua foto e um '
        'código que identifica a sua conta lá, que ficam na conta online. O '
        'aplicativo mostra só o nome e o e-mail e nunca recebe a sua senha do '
        'Google.\n'
        '• Foto de perfil (opcional): exibida no seu perfil; é recortada e '
        'redesenhada no aparelho para remover metadados ocultos (como '
        'localização) antes de ser salva ou enviada.\n'
        '• Links de redes sociais (opcionais): exibidos apenas quando você '
        'escolhe informá-los.\n'
        '• Progresso, quizzes e troféus: registrar sua evolução educacional '
        'individual na trilha.',
  ),
  SecaoPrivacidade(
    titulo: '3. Onde os dados ficam',
    conteudo:
        'Os dados ficam no banco SQLite deste aparelho (ou navegador), e o '
        'aplicativo funciona sem internet. Para você entrar em outros '
        'aparelhos e não perder o progresso, uma cópia da conta (nome, '
        'e-mail, foto, redes sociais, progresso, quizzes, troféus e o registro '
        'deste consentimento) fica no Supabase, serviço de banco de dados que '
        'atua como operador, em servidores na região de São Paulo (Brasil). '
        'Cada pessoa só tem acesso aos próprios dados.\n'
        'Os e-mails com códigos são enviados pelo Gmail (Google), que recebe '
        'só o seu endereço de e-mail e a mensagem com o código, e pode '
        'processá-los fora do Brasil. Se você entrar com o Google, ele também '
        'sabe que você usa o aplicativo. Fora esses serviços, o aplicativo não '
        'compartilha informações com terceiros e não utiliza rastreadores de '
        'publicidade ou analytics.',
  ),
  SecaoPrivacidade(
    titulo: '4. Acompanhamento pelo responsável pelo TCC',
    conteudo:
        'O autor do TCC, com a supervisão do orientador, pode consultar numa '
        'área restrita do aplicativo o seu nome, e-mail, datas de criação e '
        'de último acesso e o progresso educacional (lições, quizzes, troféus, '
        'nível e pontos). A finalidade é exclusivamente acompanhar o uso do '
        'protótipo e avaliá-lo no trabalho acadêmico. Senha, foto e redes '
        'sociais não fazem parte dessa consulta. Os alunos não veem os dados '
        'uns dos outros, e não há ranking entre eles.',
  ),
  SecaoPrivacidade(
    titulo: '5. Base legal e consentimento (Art. 7º, I e Art. 8º)',
    conteudo:
        'O tratamento dos seus dados ocorre mediante seu consentimento livre, '
        'informado e inequívoco fornecido no momento da criação da conta ou '
        'na primeira entrada com o Google. '
        'Registramos a data e a versão deste aviso aceitas por você.',
  ),
  SecaoPrivacidade(
    titulo: '6. Seus direitos como titular (Art. 18 da LGPD)',
    conteudo:
        'A qualquer momento, na tela Perfil > Privacidade e dados (LGPD), você '
        'pode:\n'
        '• Consultar quais dados estão armazenados;\n'
        '• Corrigir seu nome, e-mail, foto ou redes sociais;\n'
        '• Exportar uma cópia estruturada (JSON) dos seus dados;\n'
        '• Revogar o consentimento e excluir definitivamente sua conta e todo '
        'o histórico, neste aparelho e na conta online.',
  ),
];

/// Gera uma cópia estruturada em JSON dos dados pessoais e educacionais da
/// conta para atender ao direito de acesso e portabilidade (Art. 18, II e V).
///
/// Credenciais sensíveis (hash e sal de senha) nunca são incluídas.
String gerarExportacaoDadosLgpd({
  required Conta conta,
  required Set<String> licoesConcluidas,
  required Map<String, ResultadoQuiz> resultadosQuiz,
  required Map<Conquista, DateTime> conquistas,
}) {
  final dados = <String, Object?>{
    'aplicativo': 'FitTrilha',
    'exportadoEm': DateTime.now().toIso8601String(),
    'versaoPrivacidadeVigente': versaoAvisoPrivacidade,
    'conta': {
      'nome': conta.nome,
      'email': conta.email,
      'contaOnline': conta.online,
      'possuiFoto': conta.foto != null,
      'redesSociais': {
        for (final entry in conta.redes.entries) entry.key.name: entry.value,
      },
      'consentimentoLgpd': {
        'registradoEm': conta.consentimentoLgpdEm?.toIso8601String(),
        'versaoAviso': conta.versaoPrivacidade,
      },
    },
    'progressoEducacional': {
      // Lições e desafios concluídos: as etapas da trilha.
      'etapasConcluidas': licoesConcluidas.toList()..sort(),
      'quizzes': [
        for (final r in resultadosQuiz.values)
          {
            'quizId': r.quizId,
            'melhorAcertos': r.melhorAcertos,
            'totalPerguntas': r.totalPerguntas,
            'tentativas': r.tentativas,
            'aprovado': r.aprovado,
            'atualizadoEm': r.atualizadoEm.toIso8601String(),
          },
      ],
      'trofeus': [
        for (final entry in conquistas.entries)
          {
            'id': entry.key.name,
            'titulo': entry.key.titulo,
            'obtidoEm': entry.value.toIso8601String(),
          },
      ],
    },
  };
  return const JsonEncoder.withIndent('  ').convert(dados);
}
