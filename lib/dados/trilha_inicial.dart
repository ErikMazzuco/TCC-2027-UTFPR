import '../dominio/modulo.dart';

const _guia =
    'Guia de Atividade Física para a População Brasileira '
    '(Ministério da Saúde, 2021)';

/// Esboço da trilha. Os temas e a ordem definitivos serão justificados no
/// modelo de trilhas (Seção 3.2.3).
///
/// Os textos são adaptados da fonte indicada em cada lição.
const trilhaInicial = <Modulo>[
  Modulo(
    numero: 1,
    titulo: 'Fundamentos da atividade física',
    objetivo: 'Explicar a diferença entre atividade física e exercício físico.',
    status: StatusModulo.disponivel,
    licoes: [
      Licao(
        id: 'm1-atividade-fisica',
        titulo: 'O que é atividade física',
        fonte: '$_guia, p. 7 e 8.',
        paginas: [
          PaginaLicao(
            'Corpo em movimento',
            'Atividade física é um comportamento que envolve movimentos '
                'voluntários do corpo e gasta mais energia do que ficar em '
                'repouso.',
          ),
          PaginaLicao(
            'Ela já está no seu dia',
            'Caminhar, subir escadas, dançar, limpar a casa e passear com o '
                'cachorro são atividades físicas. Esportes e lutas também, '
                'mas não são o único jeito.',
          ),
          PaginaLicao(
            'Um pouco já conta',
            'Fazer qualquer atividade física, no tempo e no lugar em que for '
                'possível, é melhor do que não fazer nada. Mesmo um pouco '
                'pode trazer benefícios para a saúde.',
          ),
        ],
      ),
      Licao(
        id: 'm1-dominios',
        titulo: 'Onde ela acontece',
        fonte: '$_guia, p. 7 e 8.',
        paginas: [
          PaginaLicao(
            'No tempo livre',
            'É a atividade que você escolhe fazer no lazer, pelo que gosta e '
                'pelo que tem à mão: correr, nadar, dançar, jogar futebol ou '
                'fazer musculação.',
          ),
          PaginaLicao(
            'No deslocamento',
            'É quando você se movimenta para ir de um lugar a outro: a pé, de '
                'bicicleta, de skate ou manejando a cadeira de rodas.',
          ),
          PaginaLicao(
            'No trabalho ou no estudo',
            'É a que faz parte das suas tarefas: plantar, carregar objetos, '
                'varrer ou participar da aula de educação física.',
          ),
          PaginaLicao(
            'Nas tarefas domésticas',
            'É a que você faz para cuidar do lar e da família: lavar, varrer, '
                'cuidar das plantas ou fazer compras.',
          ),
        ],
      ),
      Licao(
        id: 'm1-intensidade',
        titulo: 'Leve, moderada ou vigorosa',
        fonte: '$_guia, p. 8.',
        paginas: [
          PaginaLicao(
            'O que é intensidade',
            'É o grau de esforço que uma atividade exige. Em geral, quanto '
                'maior a intensidade, mais aumentam os batimentos do coração, '
                'a respiração e o gasto de energia.',
          ),
          PaginaLicao(
            'Leve',
            'O esforço é mínimo. Dá para conversar normalmente e até cantar. '
                'Em uma escala de esforço de 0 a 10, fica entre 1 e 4.',
          ),
          PaginaLicao(
            'Moderada',
            'A respiração fica mais rápida que o normal. Você conversa com '
                'dificuldade e não consegue cantar. Na escala de 0 a 10, fica '
                'em 5 e 6.',
          ),
          PaginaLicao(
            'Vigorosa',
            'O esforço é grande e a respiração fica muito mais rápida. Não dá '
                'nem para conversar. Na escala de 0 a 10, fica em 7 e 8.',
          ),
        ],
      ),
      Licao(
        id: 'm1-exercicio-fisico',
        titulo: 'O que é exercício físico',
        fonte: '$_guia, p. 9.',
        paginas: [
          PaginaLicao(
            'Um tipo de atividade física',
            'Exercício físico é uma atividade física planejada, estruturada e '
                'repetitiva.',
          ),
          PaginaLicao(
            'Ele tem um objetivo',
            'O exercício é feito para melhorar ou manter as capacidades '
                'físicas e o peso adequado.',
          ),
          PaginaLicao(
            'Qual é a diferença?',
            'Todo exercício físico é uma atividade física, mas nem toda '
                'atividade física é um exercício. Varrer a casa é atividade '
                'física. Seguir um treino planejado é exercício físico.',
          ),
        ],
      ),
      Licao(
        id: 'm1-capacidades',
        titulo: 'As capacidades físicas',
        fonte: '$_guia, p. 9.',
        paginas: [
          PaginaLicao(
            'Aptidão cardiorrespiratória',
            'Ajuda você a se deslocar e a fazer as atividades do dia a dia sem '
                'ficar cansado.',
          ),
          PaginaLicao(
            'Força',
            'Ajuda você a carregar objetos, como as sacolas do supermercado.',
          ),
          PaginaLicao(
            'Flexibilidade',
            'Ajuda você a se vestir ou a agachar para pegar algo no chão sem '
                'dificuldade.',
          ),
          PaginaLicao(
            'Equilíbrio',
            'Ajuda você a manter a postura e a sustentar o corpo.',
          ),
        ],
      ),
    ],
  ),
  Modulo(
    numero: 2,
    titulo: 'Grupos musculares',
    objetivo: 'Identificar os principais grupos musculares do corpo.',
    status: StatusModulo.emBreve,
  ),
];
