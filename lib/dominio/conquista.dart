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
  ),
  primeiraResposta(
    'Primeira resposta',
    'Responda ao seu primeiro quiz.',
    emBreve: true,
  ),
  naPontaDaLingua(
    'Na ponta da língua',
    'Acerte todas as perguntas de um quiz.',
    emBreve: true,
  ),
  baseFormada(
    'Base formada',
    'Conclua o módulo 1, Fundamentos da atividade física.',
    emBreve: true,
  );

  const Conquista(this.titulo, this.comoGanhar, {this.emBreve = false});

  final String titulo;
  final String comoGanhar;

  /// Depende de uma parte do app que ainda não existe.
  final bool emBreve;
}
