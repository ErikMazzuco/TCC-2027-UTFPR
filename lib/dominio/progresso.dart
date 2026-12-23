import 'conquista.dart';
import 'modulo.dart';
import 'quiz.dart';

/// Níveis pedagógicos individuais (Seções 2.1.2 e 2.1.3 do TCC).
///
/// Os pontos só são obtidos por marcos reais de aprendizagem (lições concluídas
/// e aprovação/domínio em quizzes), evitando acúmulo repetitivo sem significado
/// (Zuckerman e Gal-Oz, 2014; Kapp, 2012).
enum NivelAprendizagem {
  iniciante(
    1,
    'Iniciante em movimento',
    0,
    'Dando os primeiros passos nos conceitos básicos.',
  ),
  explorador(
    2,
    'Explorador de conceitos',
    40,
    'Construindo vocabulário sobre atividade física no dia a dia.',
  ),
  consciente(
    3,
    'Praticante consciente',
    100,
    'Diferenciando atividade física, intensidade e exercício.',
  ),
  baseConsolidada(
    4,
    'Base consolidada',
    150,
    'Fundamentos dominados com aprovação no quiz.',
  ),
  corpoEmFoco(
    5,
    'Corpo em foco',
    230,
    'Reconhecendo os músculos que movem o corpo.',
  ),
  movimentoConsciente(
    6,
    'Movimento consciente',
    300,
    'Fundamentos e grupos musculares compreendidos.',
  ),
  recuperacaoEmDia(
    7,
    'Recuperação em dia',
    430,
    'Entendendo o papel do descanso e do sono.',
  ),
  movimentoSeguro(
    8,
    'Movimento seguro',
    560,
    'Decidindo quando seguir, ajustar ou parar.',
  );

  const NivelAprendizagem(
    this.numero,
    this.titulo,
    this.pontosMinimos,
    this.descricao,
  );

  final int numero;
  final String titulo;
  final int pontosMinimos;
  final String descricao;

  NivelAprendizagem? get proximo =>
      index + 1 < values.length ? values[index + 1] : null;

  static NivelAprendizagem paraPontos(int pontos) {
    var atual = values.first;
    for (final nivel in values) {
      if (pontos >= nivel.pontosMinimos) atual = nivel;
    }
    return atual;
  }
}

/// Resumo consolidado do progresso individual, sem comparação social punitiva.
class ResumoProgresso {
  const ResumoProgresso({
    required this.licoesConcluidas,
    required this.totalLicoesDisponiveis,
    required this.quizzesAprovados,
    required this.totalQuizzesDisponiveis,
    required this.desafiosConcluidos,
    required this.totalDesafiosDisponiveis,
    required this.trofeusConquistados,
    required this.totalTrofeus,
    required this.pontos,
    required this.nivel,
    required this.proximoPasso,
  });

  static const pontosPorLicao = 20;

  /// Vale uma vez, na primeira conclusão: jogar de novo é só para praticar.
  static const pontosPorDesafio = 20;
  static const pontosPorQuizAprovado = 50;
  static const bonusQuizGabaritado = 20;

  final int licoesConcluidas;
  final int totalLicoesDisponiveis;
  final int quizzesAprovados;
  final int totalQuizzesDisponiveis;
  final int desafiosConcluidos;
  final int totalDesafiosDisponiveis;
  final int trofeusConquistados;
  final int totalTrofeus;
  final int pontos;
  final NivelAprendizagem nivel;
  final String proximoPasso;

  /// Progresso dentro do nível atual (0.0 a 1.0).
  double get progressoNoNivel {
    final proximo = nivel.proximo;
    if (proximo == null) return 1.0;
    final faixa = proximo.pontosMinimos - nivel.pontosMinimos;
    if (faixa <= 0) return 1.0;
    return ((pontos - nivel.pontosMinimos) / faixa).clamp(0.0, 1.0);
  }

  /// Pontos restantes para o próximo nível, ou 0 quando já está no máximo.
  int get pontosFaltantesProximoNivel {
    final proximo = nivel.proximo;
    if (proximo == null) return 0;
    return (proximo.pontosMinimos - pontos).clamp(0, proximo.pontosMinimos);
  }

  factory ResumoProgresso.calcular({
    required List<Modulo> trilha,
    required Set<String> licoesConcluidas,
    required Map<String, ResultadoQuiz> resultadosQuiz,
    required Map<Conquista, DateTime> conquistas,
  }) {
    var totalLicoes = 0;
    var feitas = 0;
    var totalQuizzes = 0;
    var aprovados = 0;
    var totalDesafios = 0;
    var desafiosFeitos = 0;
    var pontos = 0;
    String? proximoPasso;

    for (final modulo in trilha) {
      if (!modulo.disponivel) continue;
      totalLicoes += modulo.licoes.length;
      final feitasNoModulo = modulo.licoesFeitas(licoesConcluidas);
      feitas += feitasNoModulo;
      pontos += feitasNoModulo * pontosPorLicao;

      final proximaLicao = modulo.licaoAtual(licoesConcluidas);
      if (proximoPasso == null && proximaLicao != null) {
        proximoPasso = 'Próxima lição: ${proximaLicao.titulo}';
      }

      final desafio = modulo.desafio;
      final desafioFeito =
          desafio != null && licoesConcluidas.contains(desafio.id);
      if (desafio != null) {
        totalDesafios++;
        if (desafioFeito) {
          desafiosFeitos++;
          pontos += pontosPorDesafio;
        }
      }

      final quiz = modulo.quiz;
      final quizAprovado =
          quiz != null && (resultadosQuiz[quiz.id]?.aprovado ?? false);
      // Depois das lições, o desafio vem antes do quiz: ele aplica os
      // conceitos e prepara para a verificação.
      if (proximoPasso == null &&
          desafio != null &&
          !desafioFeito &&
          !quizAprovado &&
          modulo.todasLicoesConcluidas(licoesConcluidas)) {
        proximoPasso = 'Fazer o desafio "${desafio.titulo}"';
      }

      if (quiz != null) {
        totalQuizzes++;
        final resultado = resultadosQuiz[quiz.id];
        if (resultado?.aprovado ?? false) {
          aprovados++;
          pontos += pontosPorQuizAprovado;
          if (resultado!.gabaritou) pontos += bonusQuizGabaritado;
        } else if (proximoPasso == null &&
            modulo.todasLicoesConcluidas(licoesConcluidas)) {
          proximoPasso = 'Responder o quiz do módulo ${modulo.numero}';
        }
      }
    }

    return ResumoProgresso(
      licoesConcluidas: feitas,
      totalLicoesDisponiveis: totalLicoes,
      quizzesAprovados: aprovados,
      totalQuizzesDisponiveis: totalQuizzes,
      desafiosConcluidos: desafiosFeitos,
      totalDesafiosDisponiveis: totalDesafios,
      // Troféus aposentados ficam no banco, mas não contam.
      trofeusConquistados: conquistas.keys
          .where(Conquista.visiveis.contains)
          .length,
      totalTrofeus: Conquista.visiveis.length,
      pontos: pontos,
      nivel: NivelAprendizagem.paraPontos(pontos),
      proximoPasso:
          proximoPasso ??
          'Trilha completa! Revise as lições, refaça os quizzes ou jogue os '
              'desafios quando quiser.',
    );
  }
}
