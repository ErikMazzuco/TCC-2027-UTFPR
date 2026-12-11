import '../dominio/modulo.dart';

/// Esboço da trilha. Os temas e a ordem definitivos serão justificados no
/// modelo de trilhas (Seção 3.2.3) e depois virão do banco local.
const trilhaInicial = <Modulo>[
  Modulo(
    numero: 1,
    titulo: 'Fundamentos da atividade física',
    objetivo: 'Explicar a diferença entre atividade física e exercício físico.',
    status: StatusModulo.disponivel,
    topicos: [
      'O que é atividade física',
      'O que é exercício físico',
      'Termos básicos da academia',
    ],
  ),
  Modulo(
    numero: 2,
    titulo: 'Grupos musculares',
    objetivo: 'Identificar os principais grupos musculares do corpo.',
    status: StatusModulo.emBreve,
  ),
];
