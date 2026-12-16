/// Troféus da plataforma. O nome de cada valor é gravado no banco, então não
/// renomeie os que já existem.
///
/// Cada troféu marca um passo da aprendizagem, nunca uma ação sem relação com
/// o conteúdo: pontos e recompensas sem significado não sustentam mudanças
/// (Seção 2.1.4 do TCC).
enum Conquista {
  pontoDePartida(
    'Ponto de partida',
    'Conheça o objetivo do módulo 1 ou conclua a primeira lição.',
    finalidade: 'Valorizar o início consciente da jornada de aprendizagem.',
  ),
  primeiraResposta(
    'Primeira resposta',
    'Responda ao seu primeiro quiz de verificação.',
    finalidade: 'Reduzir o receio de errar ao testar o próprio entendimento.',
  ),
  naPontaDaLingua(
    'Na ponta da língua',
    'Acerte todas as perguntas de um quiz.',
    finalidade: 'Reconhecer o domínio completo dos conceitos avaliados.',
  ),
  baseFormada(
    'Base formada',
    'Conclua as lições e seja aprovado no quiz do módulo 1.',
    finalidade: 'Celebrar a consolidação dos fundamentos da atividade física.',
  ),
  conexoesCertas(
    'Conexões certas',
    'Complete o desafio "Ligue os pares" do módulo 1.',
    finalidade:
        'Reconhecer a aplicação dos conceitos a situações do dia a dia, '
        'objetivo dos desafios (objetivo específico 3 do TCC).',
  );

  const Conquista(
    this.titulo,
    this.comoGanhar, {
    required this.finalidade,
  });

  final String titulo;
  final String comoGanhar;

  /// Relação pedagógica que justifica a existência da conquista (TCC, Seção 2.1.2).
  final String finalidade;
}
