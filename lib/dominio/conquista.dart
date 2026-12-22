/// Fileiras da aba Troféus: cada uma com quatro troféus do mesmo tipo.
enum CategoriaConquista {
  chegada('Chegada aos módulos'),
  quizzes('Quizzes respondidos'),
  modulos('Módulos concluídos'),
  jogos('Jogos');

  const CategoriaConquista(this.titulo);

  final String titulo;
}

/// Troféus da plataforma. O nome de cada valor é gravado no banco (no
/// aparelho e na conta online), então não renomeie nem apague os que já
/// existem: a ordem aqui não importa para o banco.
///
/// Cada troféu marca um passo da aprendizagem, nunca uma ação sem relação com
/// o conteúdo: pontos e recompensas sem significado não sustentam mudanças
/// (Seção 2.1.4 do TCC).
enum Conquista {
  // Chegada aos módulos: conhecer o módulo ou concluir a primeira lição dele.
  pontoDePartida(
    'Ponto de partida',
    'Chegue ao módulo 1: abra o módulo para ver o objetivo ou conclua a '
        'primeira lição.',
    finalidade: 'Valorizar o início consciente da jornada de aprendizagem.',
    categoria: CategoriaConquista.chegada,
    modulo: 1,
  ),
  chegadaModulo2(
    'Novo território',
    'Chegue ao módulo 2: abra o módulo depois de liberá-lo ou conclua a '
        'primeira lição dele.',
    finalidade: 'Reconhecer a passagem para um novo tema da trilha.',
    categoria: CategoriaConquista.chegada,
    modulo: 2,
  ),
  chegadaModulo3(
    'Terceira parada',
    'Chegue ao módulo 3: abra o módulo depois de liberá-lo ou conclua a '
        'primeira lição dele.',
    finalidade: 'Reconhecer a passagem para um novo tema da trilha.',
    categoria: CategoriaConquista.chegada,
    modulo: 3,
  ),
  chegadaModulo4(
    'Quarta parada',
    'Chegue ao módulo 4, quando ele for lançado.',
    finalidade: 'Reconhecer a passagem para um novo tema da trilha.',
    categoria: CategoriaConquista.chegada,
    modulo: 4,
  ),

  // Quizzes respondidos: conta quizzes de módulos diferentes.
  primeiraResposta(
    'Primeira resposta',
    'Responda ao seu primeiro quiz de verificação.',
    finalidade: 'Reduzir o receio de errar ao testar o próprio entendimento.',
    categoria: CategoriaConquista.quizzes,
    quizzes: 1,
  ),
  doisQuizzes(
    'Pegando o ritmo',
    'Responda aos quizzes de 2 módulos diferentes.',
    finalidade: 'Incentivar a verificação do entendimento a cada módulo.',
    categoria: CategoriaConquista.quizzes,
    quizzes: 2,
  ),
  tresQuizzes(
    'Sem medo de errar',
    'Responda aos quizzes de 3 módulos diferentes.',
    finalidade: 'Incentivar a verificação do entendimento a cada módulo.',
    categoria: CategoriaConquista.quizzes,
    quizzes: 3,
  ),
  todosOsQuizzes(
    'Tudo verificado',
    'Responda aos quizzes dos 4 módulos da trilha.',
    finalidade: 'Reconhecer a verificação de toda a trilha.',
    categoria: CategoriaConquista.quizzes,
    quizzes: 4,
  ),

  // Módulos concluídos: todas as lições e aprovação no quiz do módulo.
  baseFormada(
    'Base formada',
    'Conclua o módulo 1: todas as lições e aprovação no quiz.',
    finalidade: 'Celebrar a consolidação dos fundamentos da atividade física.',
    categoria: CategoriaConquista.modulos,
    modulo: 1,
  ),
  moduloConcluido2(
    'Corpo em foco',
    'Conclua o módulo 2: todas as lições e aprovação no quiz.',
    finalidade: 'Celebrar o reconhecimento dos principais grupos musculares.',
    categoria: CategoriaConquista.modulos,
    modulo: 2,
  ),
  moduloConcluido3(
    'Terceiro degrau',
    'Conclua o módulo 3: todas as lições e aprovação no quiz.',
    finalidade: 'Celebrar a compreensão do papel do descanso.',
    categoria: CategoriaConquista.modulos,
    modulo: 3,
  ),
  moduloConcluido4(
    'Trilha completa',
    'Conclua o módulo 4, quando ele for lançado.',
    finalidade: 'Celebrar a conclusão de toda a trilha.',
    categoria: CategoriaConquista.modulos,
    modulo: 4,
  ),

  // Jogos: um troféu por jogo. Os que ainda não existem ficam em segredo. O
  // nome no código é o que está gravado no banco: quando o jogo chega, mudam
  // só os textos.
  conexoesCertas(
    'Conexões certas',
    'Complete o jogo "Ligue os pares".',
    finalidade:
        'Reconhecer a aplicação dos conceitos a situações do dia a dia, '
        'objetivo dos desafios (objetivo específico 3 do TCC).',
    categoria: CategoriaConquista.jogos,
  ),
  jogoSecreto2(
    'Corpo mapeado',
    'Complete o jogo "Mapa do corpo".',
    finalidade:
        'Reconhecer a localização e a função dos grupos musculares no corpo '
        '(objetivo específico 3 do TCC).',
    categoria: CategoriaConquista.jogos,
  ),
  jogoSecreto3(
    'Memória afiada',
    'Complete o "Jogo da memória".',
    finalidade:
        'Reconhecer a associação entre os conceitos de recuperação e as suas '
        'descrições (objetivo específico 3 do TCC).',
    categoria: CategoriaConquista.jogos,
  ),
  jogoSecreto4(
    'Troféu secreto',
    'Este troféu chega junto com um jogo novo. Fique de olho!',
    finalidade: 'Reservado para um jogo futuro.',
    categoria: CategoriaConquista.jogos,
    secreta: true,
  ),

  /// Aposentado na grade de quatro fileiras (#54). Continua aqui só porque
  /// já foi gravado no banco de quem o ganhou; não aparece nem conta.
  naPontaDaLingua(
    'Na ponta da língua',
    'Acerte todas as perguntas de um quiz.',
    finalidade: 'Reconhecer o domínio completo dos conceitos avaliados.',
  );

  const Conquista(
    this.titulo,
    this.comoGanhar, {
    required this.finalidade,
    this.categoria,
    this.modulo,
    this.quizzes,
    this.secreta = false,
  });

  final String titulo;
  final String comoGanhar;

  /// Relação pedagógica que justifica a existência da conquista (TCC, Seção 2.1.2).
  final String finalidade;

  /// Fileira da aba Troféus. Nula nos troféus aposentados.
  final CategoriaConquista? categoria;

  /// Módulo a que o troféu se refere (chegada e conclusão).
  final int? modulo;

  /// Quantos quizzes de módulos diferentes é preciso responder.
  final int? quizzes;

  /// Ainda sem regra: mostra só um ponto de interrogação.
  final bool secreta;

  /// Os que aparecem e contam, na ordem da aba Troféus.
  static final List<Conquista> visiveis = [
    for (final categoria in CategoriaConquista.values)
      ...daCategoria(categoria),
  ];

  static List<Conquista> daCategoria(CategoriaConquista categoria) => [
    for (final conquista in values)
      if (conquista.categoria == categoria) conquista,
  ];

  /// Troféu de chegada ao módulo, se houver.
  static Conquista? chegadaAo(int modulo) =>
      _doModulo(CategoriaConquista.chegada, modulo);

  /// Troféu de conclusão do módulo, se houver.
  static Conquista? conclusaoDo(int modulo) =>
      _doModulo(CategoriaConquista.modulos, modulo);

  /// Troféus de quizzes que valem para quem já respondeu a [respondidos]
  /// quizzes de módulos diferentes.
  static List<Conquista> porQuizzesRespondidos(int respondidos) => [
    for (final conquista in daCategoria(CategoriaConquista.quizzes))
      if (respondidos >= conquista.quizzes!) conquista,
  ];

  static Conquista? _doModulo(CategoriaConquista categoria, int modulo) {
    for (final conquista in daCategoria(categoria)) {
      if (conquista.modulo == modulo) return conquista;
    }
    return null;
  }
}
