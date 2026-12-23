import '../dominio/conquista.dart';
import '../dominio/desafio.dart';
import '../dominio/jogo_memoria.dart';
import '../dominio/mapa_corpo.dart';
import '../dominio/modulo.dart';
import '../dominio/quiz.dart';
import '../dominio/semaforo_seguranca.dart';

const _guia =
    'Guia de Atividade Física para a População Brasileira '
    '(Ministério da Saúde, 2021)';

/// Fonte do Módulo 2: o Guia não trata de grupos musculares (#21). Livro
/// universitário aberto (CC BY-NC-SA 4.0), citado por seção.
const _openstax = 'Betts et al., Anatomy and Physiology 2e (OpenStax, 2022)';

/// Fonte da lição sobre sono do Módulo 3 (#59): páginas "How Much Sleep Is
/// Enough?" e "How Sleep Affects Your Health".
const _nhlbi =
    'National Heart, Lung, and Blood Institute, How Sleep Works e Sleep '
    'Deprivation and Deficiency (NIH, 2022)';

/// Fontes do Módulo 4 (#60), além do Guia.
const _medlineLesoes =
    'MedlinePlus, How to avoid exercise injuries (National Library of '
    'Medicine, 2026)';
const _medlineCalor =
    'MedlinePlus, Heat emergencies (National Library of Medicine, 2025)';
const _insolacao =
    'Biblioteca Virtual em Saúde, Insolação (Ministério da Saúde, 2013)';
const _urgencias =
    'Ministério da Saúde, Infarto e SAMU 192 (gov.br, acesso em dez. 2026)';

/// Aviso educativo obrigatório segundo o escopo do TCC (Seções 2.4 e 3.2.3).
const avisoEducativoTcc =
    'Conteúdo introdutório com finalidade educativa, baseado em referências '
    'oficiais de saúde. Não substitui a orientação individual de profissionais '
    'habilitados.';

/// Trilha inicial do protótipo. Os temas e critérios de progressão seguem a
/// organização pedagógica descrita na Seção 2.3 e 3.2.3 do TCC.
///
/// Os textos são adaptados da fonte indicada em cada lição e pergunta.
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
        objetivo:
            'Reconhecer a atividade física como qualquer movimento voluntário '
            'com gasto de energia acima do repouso.',
        pontoChave:
            'Atividade física vai muito além da academia: qualquer movimento '
            'voluntário do corpo que gasta mais energia que o repouso já traz '
            'benefícios para a saúde.',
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
        objetivo:
            'Identificar os quatro domínios do cotidiano em que a atividade '
            'física pode acontecer.',
        pontoChave:
            'A atividade física acontece em quatro domínios: tempo livre, '
            'deslocamento, trabalho ou estudo e tarefas domésticas.',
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
        objetivo:
            'Diferenciar atividades leves, moderadas e vigorosas usando sinais '
            'de esforço e respiração.',
        pontoChave:
            'A intensidade indica o esforço exigido: na leve dá para cantar '
            '(1–4/10); na moderada conversa-se com dificuldade (5–6/10); na '
            'vigorosa não dá para conversar (7–8/10).',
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
        objetivo:
            'Explicar por que todo exercício físico é atividade física, mas '
            'nem toda atividade física é exercício.',
        pontoChave:
            'Exercício físico é uma atividade física planejada, estruturada e '
            'repetitiva, feita com o objetivo de melhorar ou manter as '
            'capacidades físicas e o peso adequado.',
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
        objetivo:
            'Associar aptidão cardiorrespiratória, força, flexibilidade e '
            'equilíbrio a situações do cotidiano.',
        pontoChave:
            'As quatro capacidades físicas básicas — aptidão '
            'cardiorrespiratória, força, flexibilidade e equilíbrio — apoiam '
            'desde carregar sacolas até manter a postura no dia a dia.',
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
    desafio: DesafioPares(
      id: 'm1-desafio-pares',
      titulo: 'Ligue os pares',
      conquista: Conquista.conexoesCertas,
      objetivo:
          'Aplicar os conceitos do módulo a situações do dia a dia, ligando '
          'cada uma ao domínio, à intensidade ou à capacidade física certa.',
      fonte: '$_guia, p. 7 a 9.',
      fases: [
        FaseDesafio(
          titulo: 'Onde ela acontece',
          licaoId: 'm1-dominios',
          instrucao: 'Ligue cada situação ao domínio em que ela acontece.',
          conceitos: [
            ConceitoDesafio(
              nome: 'Tempo livre',
              explicacao:
                  'Tempo livre é a atividade que você escolhe fazer no lazer, '
                  'pelo que gosta.',
              exemplos: [
                'Jogar futebol com os amigos no fim de semana',
                'Dançar por diversão',
                'Nadar nas férias',
              ],
            ),
            ConceitoDesafio(
              nome: 'Deslocamento',
              explicacao:
                  'Deslocamento é se movimentar para ir de um lugar a outro.',
              exemplos: [
                'Pedalar até a escola',
                'Ir a pé até o ponto de ônibus',
                'Ir de skate até a casa de um amigo',
              ],
            ),
            ConceitoDesafio(
              nome: 'Trabalho ou estudo',
              explicacao:
                  'Trabalho ou estudo é a atividade que faz parte das suas '
                  'tarefas no trabalho ou na escola.',
              exemplos: [
                'Carregar caixas no trabalho',
                'Participar da aula de educação física',
                'Plantar e colher na lavoura',
              ],
            ),
            ConceitoDesafio(
              nome: 'Tarefas domésticas',
              explicacao:
                  'Tarefas domésticas são o que você faz para cuidar do lar e '
                  'da família.',
              exemplos: [
                'Varrer a casa',
                'Cuidar das plantas do quintal',
                'Lavar a roupa',
              ],
            ),
          ],
        ),
        FaseDesafio(
          titulo: 'Leve, moderada ou vigorosa',
          licaoId: 'm1-intensidade',
          instrucao: 'Ligue cada sinal do corpo à intensidade da atividade.',
          conceitos: [
            ConceitoDesafio(
              nome: 'Leve',
              explicacao:
                  'Na intensidade leve o esforço é mínimo: dá para conversar e '
                  'até cantar.',
              exemplos: [
                'Dá para conversar e até cantar',
                'Esforço entre 1 e 4, numa escala de 0 a 10',
              ],
            ),
            ConceitoDesafio(
              nome: 'Moderada',
              explicacao:
                  'Na intensidade moderada a respiração acelera: você conversa '
                  'com dificuldade e não consegue cantar.',
              exemplos: [
                'Dá para conversar, mas não para cantar',
                'Esforço 5 ou 6, numa escala de 0 a 10',
              ],
            ),
            ConceitoDesafio(
              nome: 'Vigorosa',
              explicacao:
                  'Na intensidade vigorosa a respiração fica muito rápida e '
                  'não dá nem para conversar.',
              exemplos: [
                'Não dá nem para conversar',
                'Esforço 7 ou 8, numa escala de 0 a 10',
              ],
            ),
          ],
        ),
        FaseDesafio(
          titulo: 'As capacidades físicas',
          licaoId: 'm1-capacidades',
          instrucao:
              'Ligue cada situação à capacidade física que ela mais exige.',
          conceitos: [
            ConceitoDesafio(
              nome: 'Aptidão cardiorrespiratória',
              explicacao:
                  'A aptidão cardiorrespiratória ajuda a se deslocar e a fazer '
                  'as atividades do dia sem ficar cansado.',
              exemplos: [
                'Subir vários lances de escada sem perder o fôlego',
                'Caminhar um bom trecho sem se cansar',
              ],
            ),
            ConceitoDesafio(
              nome: 'Força',
              explicacao: 'A força ajuda a carregar objetos.',
              exemplos: [
                'Carregar as sacolas do supermercado',
                'Levantar uma caixa pesada',
              ],
            ),
            ConceitoDesafio(
              nome: 'Flexibilidade',
              explicacao:
                  'A flexibilidade ajuda a se vestir e a agachar sem '
                  'dificuldade.',
              exemplos: [
                'Agachar para pegar algo no chão',
                'Calçar os sapatos sem dificuldade',
              ],
            ),
            ConceitoDesafio(
              nome: 'Equilíbrio',
              explicacao:
                  'O equilíbrio ajuda a manter a postura e a sustentar o '
                  'corpo.',
              exemplos: [
                'Ficar em um pé só',
                'Manter a postura no ônibus em movimento',
              ],
            ),
          ],
        ),
        FaseDesafio(
          titulo: 'Os conceitos-chave',
          licaoId: 'm1-exercicio-fisico',
          instrucao: 'Ligue cada definição ao conceito certo.',
          conceitos: [
            ConceitoDesafio(
              nome: 'Atividade física',
              explicacao:
                  'Atividade física é qualquer movimento voluntário do corpo '
                  'que gasta mais energia do que o repouso.',
              exemplos: [
                'Qualquer movimento voluntário que gasta mais energia que o '
                    'repouso',
              ],
            ),
            ConceitoDesafio(
              nome: 'Exercício físico',
              explicacao:
                  'Exercício físico é a atividade física planejada, '
                  'estruturada e repetitiva, feita com um objetivo.',
              exemplos: [
                'Atividade planejada, estruturada e repetitiva, feita com um '
                    'objetivo',
              ],
            ),
            ConceitoDesafio(
              nome: 'Intensidade',
              explicacao:
                  'Intensidade é o grau de esforço que uma atividade exige.',
              exemplos: ['Grau de esforço que uma atividade exige'],
            ),
          ],
        ),
      ],
    ),
    quiz: QuizModulo(
      id: 'm1-quiz',
      titulo: 'Quiz do módulo 1',
      objetivo:
          'Verificar a compreensão dos conceitos de atividade física, domínios, '
          'intensidade, exercício físico e capacidades físicas.',
      minimoAcertos: 4,
      perguntas: [
        PerguntaQuiz(
          id: 'm1-q1',
          licaoRelacionadaId: 'm1-atividade-fisica',
          enunciado: 'O que caracteriza uma atividade física?',
          alternativas: [
            AlternativaQuiz(
              'Apenas esportes ou treinos feitos em academia.',
              feedback: 'Esportes e treinos são exemplos, mas não os únicos.',
            ),
            AlternativaQuiz(
              'Qualquer movimento voluntário do corpo que gaste mais energia '
              'do que o repouso.',
            ),
            AlternativaQuiz(
              'Somente atividades que deixam a pessoa muito ofegante.',
              feedback: 'Atividades leves também são atividade física.',
            ),
            AlternativaQuiz(
              'Apenas práticas orientadas em competições esportivas.',
              feedback:
                  'Caminhar, dançar ou limpar a casa também são atividades '
                  'físicas.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'Atividade física é qualquer movimento voluntário do corpo que '
              'aumenta o gasto de energia acima do repouso — incluindo ações '
              'do cotidiano como caminhar ou subir escadas.',
          fonte: '$_guia, p. 7 e 8.',
        ),
        PerguntaQuiz(
          id: 'm1-q2',
          licaoRelacionadaId: 'm1-dominios',
          enunciado:
              'Ir de bicicleta de casa até a faculdade ou o trabalho é um '
              'exemplo de atividade física em qual domínio?',
          alternativas: [
            AlternativaQuiz(
              'No tempo livre.',
              feedback: 'Tempo livre envolve atividades escolhidas por lazer.',
            ),
            AlternativaQuiz(
              'Nas tarefas domésticas.',
              feedback:
                  'Tarefas domésticas envolvem cuidar do lar e da família.',
            ),
            AlternativaQuiz('No deslocamento.'),
            AlternativaQuiz(
              'No trabalho ou no estudo.',
              feedback:
                  'Esse domínio refere-se às atividades executadas durante a '
                  'jornada, e não ao trajeto.',
            ),
          ],
          indiceCorreta: 2,
          explicacao:
              'O deslocamento ocorre quando você se movimenta para ir de um '
              'lugar a outro — a pé, de bicicleta, de skate ou manejando a '
              'cadeira de rodas.',
          fonte: '$_guia, p. 7 e 8.',
        ),
        PerguntaQuiz(
          id: 'm1-q3',
          licaoRelacionadaId: 'm1-intensidade',
          enunciado:
              'Durante uma atividade, a respiração fica mais rápida que o '
              'normal: você consegue conversar com dificuldade, mas não '
              'consegue cantar. Essa intensidade é:',
          alternativas: [
            AlternativaQuiz(
              'Leve (esforço de 1 a 4 em 10).',
              feedback:
                  'Na intensidade leve, ainda é possível conversar normalmente '
                  'e até cantar.',
            ),
            AlternativaQuiz('Moderada (esforço de 5 a 6 em 10).'),
            AlternativaQuiz(
              'Vigorosa (esforço de 7 a 8 em 10).',
              feedback:
                  'Na intensidade vigorosa, o esforço é tão alto que não dá '
                  'nem para conversar.',
            ),
            AlternativaQuiz(
              'Repouso (esforço 0 em 10).',
              feedback:
                  'A respiração mais rápida já indica esforço, não repouso.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'Na intensidade moderada (5 e 6 na escala de 0 a 10), os '
              'batimentos e a respiração aumentam a ponto de dificultar a '
              'conversa e impedir de cantar.',
          fonte: '$_guia, p. 8.',
        ),
        PerguntaQuiz(
          id: 'm1-q4',
          licaoRelacionadaId: 'm1-exercicio-fisico',
          enunciado:
              'Qual frase explica corretamente a relação entre atividade '
              'física e exercício físico?',
          alternativas: [
            AlternativaQuiz(
              'Os dois termos têm exatamente o mesmo significado.',
              feedback:
                  'O exercício é um subtipo mais específico de atividade '
                  'física.',
            ),
            AlternativaQuiz(
              'Toda atividade física é um exercício físico planejado.',
              feedback:
                  'Tarefas como varrer a casa são atividades físicas, mas não '
                  'são exercícios planejados.',
            ),
            AlternativaQuiz(
              'Exercício físico não gasta energia acima do repouso.',
              feedback:
                  'Como todo exercício é atividade física, ele também gasta '
                  'mais energia que o repouso.',
            ),
            AlternativaQuiz(
              'Todo exercício físico é uma atividade física planejada, '
              'estruturada e repetitiva, mas nem toda atividade física é '
              'exercício.',
            ),
          ],
          indiceCorreta: 3,
          explicacao:
              'Todo exercício físico é atividade física — porém planejada, '
              'estruturada e repetitiva para manter ou melhorar capacidades '
              'físicas e o peso adequado.',
          fonte: '$_guia, p. 9.',
        ),
        PerguntaQuiz(
          id: 'm1-q5',
          licaoRelacionadaId: 'm1-capacidades',
          enunciado:
              'Qual capacidade física ajuda principalmente a se vestir ou '
              'agachar para pegar um objeto no chão sem dificuldade?',
          alternativas: [
            AlternativaQuiz(
              'Força.',
              feedback:
                  'A força ajuda principalmente a carregar objetos, como '
                  'sacolas de supermercado.',
            ),
            AlternativaQuiz(
              'Aptidão cardiorrespiratória.',
              feedback:
                  'A aptidão cardiorrespiratória ajuda a fazer atividades do '
                  'dia a dia sem ficar cansado.',
            ),
            AlternativaQuiz('Flexibilidade.'),
            AlternativaQuiz(
              'Equilíbrio.',
              feedback:
                  'O equilíbrio atua principalmente para manter a postura e '
                  'sustentar o corpo.',
            ),
          ],
          indiceCorreta: 2,
          explicacao:
              'A flexibilidade é a capacidade que ajuda você a se vestir ou a '
              'agachar para pegar algo no chão sem dificuldade.',
          fonte: '$_guia, p. 9.',
        ),
      ],
    ),
  ),
  Modulo(
    numero: 2,
    titulo: 'Grupos musculares',
    objetivo: 'Identificar os principais grupos musculares do corpo.',
    status: StatusModulo.disponivel,
    licoes: [
      Licao(
        id: 'm2-tipos-de-musculo',
        titulo: 'Três tipos de músculo',
        objetivo:
            'Diferenciar os músculos esquelético, cardíaco e liso pelo lugar '
            'onde estão e por quem comanda cada um.',
        pontoChave:
            'O corpo tem três tipos de músculo: o esquelético, que move o '
            'corpo quando você decide; o cardíaco, do coração; e o liso, das '
            'paredes das artérias e dos órgãos internos.',
        fonte: '$_openstax, seção 10.1.',
        paginas: [
          PaginaLicao(
            'O que você comanda',
            'O músculo esquelético trabalha com os ossos para mover o corpo. '
                'Ele depende do comando do sistema nervoso: contrai quando '
                'você decide andar, pegar um copo ou sorrir.',
          ),
          PaginaLicao(
            'O que trabalha sozinho',
            'O músculo cardíaco forma o coração e bate sem você precisar '
                'pensar. O músculo liso fica nas paredes das artérias e dos '
                'órgãos internos. Os dois também respondem a hormônios e a '
                'estímulos do próprio corpo.',
          ),
          PaginaLicao(
            'O foco deste módulo',
            'Neste módulo, "grupos musculares" são conjuntos de músculos '
                'esqueléticos que trabalham juntos para mover uma parte do '
                'corpo, como os braços, as pernas ou o tronco.',
          ),
        ],
      ),
      Licao(
        id: 'm2-como-movem',
        titulo: 'Como os músculos movem o corpo',
        objetivo:
            'Explicar como os músculos esqueléticos trabalham em pares para '
            'produzir e controlar os movimentos.',
        pontoChave:
            'Os músculos esqueléticos movem os ossos por meio dos tendões e '
            'trabalham em pares: o agonista faz o movimento e o antagonista '
            'faz a ação oposta.',
        fonte: '$_openstax, seções 10.2, 11.1 e 11.5.',
        paginas: [
          PaginaLicao(
            'Músculo, tendão e osso',
            'Ao contrair, o músculo esquelético encurta e puxa o osso em que '
                'está preso. Essa ligação entre o músculo e o osso é feita '
                'pelo tendão.',
          ),
          PaginaLicao(
            'Quem faz o movimento',
            'O músculo principal de um movimento se chama agonista. Ao dobrar '
                'o cotovelo, por exemplo, o agonista é o bíceps braquial, na '
                'frente do braço.',
          ),
          PaginaLicao(
            'Quem faz o contrário',
            'O antagonista tem a ação oposta à do agonista. O tríceps '
                'braquial, atrás do braço, estende o cotovelo: é o '
                'antagonista do bíceps. Juntos, eles controlam o movimento.',
          ),
        ],
      ),
      Licao(
        id: 'm2-tronco',
        titulo: 'Os músculos do tronco',
        objetivo:
            'Reconhecer os principais músculos do tronco e a função de cada '
            'um na postura, no movimento e na respiração.',
        pontoChave:
            'No tronco, o reto do abdome flexiona a coluna, o eretor da '
            'espinha a estende e mantém a postura, e o diafragma é o músculo '
            'principal da respiração.',
        fonte: '$_openstax, seções 11.3 e 11.4.',
        paginas: [
          PaginaLicao(
            'Na frente: o abdome',
            'O reto do abdome vai das costelas até o quadril, na frente da '
                'barriga. Ele flexiona a coluna, como quando você se senta a '
                'partir da posição deitada.',
          ),
          PaginaLicao(
            'Atrás: as costas',
            'O eretor da espinha acompanha a coluna, nas costas. Ele é o '
                'principal músculo que estende a coluna e ajuda a manter o '
                'corpo ereto.',
          ),
          PaginaLicao(
            'Por dentro: a respiração',
            'O diafragma separa o peito da barriga. Contraindo e relaxando, '
                'ele é o músculo principal da respiração: faz o ar entrar e '
                'sair dos pulmões.',
          ),
        ],
      ),
      Licao(
        id: 'm2-membros',
        titulo: 'Braços e pernas',
        objetivo:
            'Relacionar os principais grupos musculares dos braços e das '
            'pernas aos movimentos que eles produzem no dia a dia.',
        pontoChave:
            'Nos braços, o deltoide afasta o braço do corpo e o bíceps e o '
            'tríceps dobram e estendem o cotovelo. Nas pernas, o quadríceps '
            'estende o joelho, os isquiotibiais o flexionam, o glúteo máximo '
            'leva a coxa para trás e a panturrilha ergue o calcanhar.',
        fonte: '$_openstax, seções 11.5 e 11.6.',
        paginas: [
          PaginaLicao(
            'Ombro e braço',
            'O deltoide cobre o ombro e é o principal músculo que afasta o '
                'braço do corpo, como ao levantar o braço para o lado. O '
                'peitoral maior, no peito, também move o braço.',
          ),
          PaginaLicao(
            'Coxa e quadril',
            'Na frente da coxa, o quadríceps femoral estende o joelho, como '
                'ao chutar uma bola. Atrás, os isquiotibiais flexionam o '
                'joelho. O glúteo máximo, no quadril, leva a coxa para trás.',
          ),
          PaginaLicao(
            'A panturrilha',
            'Na parte de trás da perna, a panturrilha reúne o gastrocnêmio e '
                'o sóleo. Eles abaixam a ponta do pé, o que faz o calcanhar '
                'subir, como ao ficar na ponta dos pés.',
          ),
        ],
      ),
    ],
    desafio: DesafioMapa(
      id: 'm2-desafio-mapa',
      titulo: 'Mapa do corpo',
      conquista: Conquista.jogoSecreto2,
      objetivo:
          'Localizar os principais grupos musculares no corpo e relacionar '
          'cada um ao movimento que ele faz.',
      fonte: '$_openstax, seções 11.3 a 11.6.',
      musculos: {
        Musculo.deltoide: FichaMusculo(
          nome: 'deltoide',
          lugar: 'No ombro',
          explicacao: 'Ele cobre o ombro e afasta o braço do corpo.',
          licaoId: 'm2-membros',
        ),
        Musculo.peitoral: FichaMusculo(
          nome: 'peitoral maior',
          lugar: 'No peito',
          explicacao: 'Ele fica no peito e também move o braço.',
          licaoId: 'm2-membros',
        ),
        Musculo.biceps: FichaMusculo(
          nome: 'bíceps braquial',
          lugar: 'Na frente do braço',
          explicacao: 'Ele dobra o cotovelo.',
          licaoId: 'm2-como-movem',
        ),
        Musculo.triceps: FichaMusculo(
          nome: 'tríceps braquial',
          lugar: 'Atrás do braço',
          explicacao: 'Ele estende o cotovelo.',
          licaoId: 'm2-como-movem',
        ),
        Musculo.retoDoAbdome: FichaMusculo(
          nome: 'reto do abdome',
          lugar: 'Na frente da barriga',
          explicacao: 'Ele vai das costelas ao quadril e flexiona a coluna.',
          licaoId: 'm2-tronco',
        ),
        Musculo.eretorDaEspinha: FichaMusculo(
          nome: 'eretor da espinha',
          lugar: 'Nas costas, ao longo da coluna',
          explicacao: 'Ele estende a coluna e ajuda a manter o corpo ereto.',
          licaoId: 'm2-tronco',
        ),
        Musculo.gluteoMaximo: FichaMusculo(
          nome: 'glúteo máximo',
          lugar: 'No quadril, atrás',
          explicacao: 'Ele leva a coxa para trás.',
          licaoId: 'm2-membros',
        ),
        Musculo.quadriceps: FichaMusculo(
          nome: 'quadríceps femoral',
          lugar: 'Na frente da coxa',
          explicacao: 'Ele estende o joelho.',
          licaoId: 'm2-membros',
        ),
        Musculo.isquiotibiais: FichaMusculo(
          nome: 'isquiotibiais',
          lugar: 'Atrás da coxa',
          explicacao: 'Eles flexionam o joelho.',
          licaoId: 'm2-membros',
        ),
        Musculo.panturrilha: FichaMusculo(
          nome: 'panturrilha',
          lugar: 'Atrás da perna, abaixo do joelho',
          explicacao: 'Ela abaixa a ponta do pé e faz o calcanhar subir.',
          licaoId: 'm2-membros',
        ),
      },
      fases: [
        FaseMapa(
          titulo: 'Onde fica',
          perguntas: [
            PerguntaMapa(Musculo.deltoide, 'Toque no deltoide.'),
            PerguntaMapa(Musculo.peitoral, 'Toque no peitoral maior.'),
            PerguntaMapa(Musculo.biceps, 'Toque no bíceps braquial.'),
            PerguntaMapa(Musculo.triceps, 'Toque no tríceps braquial.'),
            PerguntaMapa(Musculo.retoDoAbdome, 'Toque no reto do abdome.'),
            PerguntaMapa(
              Musculo.eretorDaEspinha,
              'Toque no eretor da espinha.',
            ),
            PerguntaMapa(Musculo.gluteoMaximo, 'Toque no glúteo máximo.'),
            PerguntaMapa(Musculo.quadriceps, 'Toque no quadríceps femoral.'),
            PerguntaMapa(Musculo.isquiotibiais, 'Toque nos isquiotibiais.'),
            PerguntaMapa(Musculo.panturrilha, 'Toque na panturrilha.'),
          ],
        ),
        FaseMapa(
          titulo: 'O que faz',
          perguntas: [
            PerguntaMapa(
              Musculo.deltoide,
              'Qual é o principal músculo que afasta o braço do corpo?',
            ),
            PerguntaMapa(Musculo.biceps, 'Qual músculo dobra o cotovelo?'),
            PerguntaMapa(Musculo.triceps, 'Qual músculo estende o cotovelo?'),
            PerguntaMapa(
              Musculo.retoDoAbdome,
              'Qual músculo flexiona a coluna?',
            ),
            PerguntaMapa(
              Musculo.eretorDaEspinha,
              'Qual é o principal músculo que estende a coluna?',
            ),
            PerguntaMapa(
              Musculo.gluteoMaximo,
              'Qual músculo do quadril leva a coxa para trás?',
            ),
            PerguntaMapa(
              Musculo.quadriceps,
              'Qual grupo muscular estende o joelho?',
            ),
            PerguntaMapa(
              Musculo.isquiotibiais,
              'Qual grupo muscular da coxa flexiona o joelho?',
            ),
            PerguntaMapa(
              Musculo.panturrilha,
              'Qual grupo muscular faz o calcanhar subir?',
            ),
          ],
        ),
        FaseMapa(
          titulo: 'No dia a dia',
          perguntas: [
            PerguntaMapa(
              Musculo.deltoide,
              'Você levanta o braço para o lado para chamar o ônibus. Qual '
              'músculo afasta o braço do corpo?',
            ),
            PerguntaMapa(
              Musculo.biceps,
              'Você dobra o cotovelo para levar um copo à boca. Quem faz esse '
              'movimento?',
            ),
            PerguntaMapa(
              Musculo.triceps,
              'Você estica o cotovelo para empurrar uma porta. Qual músculo do '
              'braço o estende?',
            ),
            PerguntaMapa(
              Musculo.retoDoAbdome,
              'De barriga para cima na cama, você se senta. Qual músculo '
              'flexiona a coluna?',
            ),
            PerguntaMapa(
              Musculo.eretorDaEspinha,
              'Você amarrou o tênis e agora endireita as costas. Qual músculo '
              'estende a coluna?',
            ),
            PerguntaMapa(
              Musculo.gluteoMaximo,
              'De pé, você leva a perna toda para trás. Qual músculo do '
              'quadril move a coxa?',
            ),
            PerguntaMapa(
              Musculo.quadriceps,
              'Você chuta uma bola e o joelho estica. Quem o estende?',
            ),
            PerguntaMapa(
              Musculo.isquiotibiais,
              'Você dobra o joelho para olhar a sola do tênis. Qual grupo da '
              'coxa faz isso?',
            ),
            PerguntaMapa(
              Musculo.panturrilha,
              'Você fica na ponta dos pés para alcançar a prateleira. Quem '
              'ergue o calcanhar?',
            ),
          ],
        ),
      ],
    ),
    quiz: QuizModulo(
      id: 'm2-quiz',
      titulo: 'Quiz do módulo 2',
      objetivo:
          'Verificar o reconhecimento dos tipos de músculo, do trabalho em '
          'pares e dos principais grupos musculares do tronco e dos membros.',
      minimoAcertos: 4,
      perguntas: [
        PerguntaQuiz(
          id: 'm2-q1',
          licaoRelacionadaId: 'm2-tipos-de-musculo',
          enunciado:
              'Qual tipo de músculo você controla quando decide mexer o braço?',
          alternativas: [
            AlternativaQuiz(
              'Músculo cardíaco.',
              feedback:
                  'O músculo cardíaco forma o coração e bate sem você '
                  'precisar decidir.',
            ),
            AlternativaQuiz('Músculo esquelético.'),
            AlternativaQuiz(
              'Músculo liso.',
              feedback:
                  'O músculo liso fica nas paredes das artérias e dos órgãos '
                  'internos e trabalha sem você precisar decidir.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'O músculo esquelético depende do comando do sistema nervoso: '
              'contrai quando você decide se mover.',
          fonte: '$_openstax, seção 10.1.',
        ),
        PerguntaQuiz(
          id: 'm2-q2',
          licaoRelacionadaId: 'm2-como-movem',
          enunciado: 'O que liga o músculo esquelético ao osso?',
          alternativas: [
            AlternativaQuiz(
              'O ligamento.',
              feedback: 'Quem prende o músculo ao osso é outra estrutura.',
            ),
            AlternativaQuiz(
              'A cartilagem.',
              feedback: 'Quem prende o músculo ao osso é outra estrutura.',
            ),
            AlternativaQuiz('O tendão.'),
            AlternativaQuiz(
              'O nervo.',
              feedback:
                  'O nervo leva o comando para o músculo, mas não o prende '
                  'ao osso.',
            ),
          ],
          indiceCorreta: 2,
          explicacao:
              'O tendão liga o músculo ao osso: quando o músculo contrai, '
              'puxa o osso por meio dele.',
          fonte: '$_openstax, seções 10.2 e 11.1.',
        ),
        PerguntaQuiz(
          id: 'm2-q3',
          licaoRelacionadaId: 'm2-como-movem',
          enunciado:
              'Ao dobrar o cotovelo, o bíceps braquial é o agonista. Qual é o '
              'papel do tríceps braquial nesse movimento?',
          alternativas: [
            AlternativaQuiz(
              'É outro agonista, que faz a mesma ação do bíceps.',
              feedback: 'O tríceps faz a ação oposta: estende o cotovelo.',
            ),
            AlternativaQuiz(
              'É o antagonista, com a ação oposta: estender o cotovelo.',
            ),
            AlternativaQuiz(
              'Não participa, porque fica no ombro.',
              feedback: 'O tríceps fica atrás do braço, não no ombro.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'O antagonista tem a ação oposta à do agonista. O tríceps '
              'estende o cotovelo e, junto com o bíceps, controla o '
              'movimento.',
          fonte: '$_openstax, seções 11.1 e 11.5.',
        ),
        PerguntaQuiz(
          id: 'm2-q4',
          licaoRelacionadaId: 'm2-tronco',
          enunciado: 'Qual é o músculo principal da respiração?',
          alternativas: [
            AlternativaQuiz(
              'O reto do abdome.',
              feedback: 'O reto do abdome flexiona a coluna.',
            ),
            AlternativaQuiz('O diafragma.'),
            AlternativaQuiz(
              'O eretor da espinha.',
              feedback:
                  'O eretor da espinha estende a coluna e ajuda na postura.',
            ),
            AlternativaQuiz(
              'O deltoide.',
              feedback: 'O deltoide fica no ombro e move o braço.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'O diafragma separa o peito da barriga. Ao contrair e relaxar, '
              'faz o ar entrar e sair dos pulmões.',
          fonte: '$_openstax, seção 11.4.',
        ),
        PerguntaQuiz(
          id: 'm2-q5',
          licaoRelacionadaId: 'm2-membros',
          enunciado:
              'Qual grupo muscular estende o joelho, como ao chutar uma bola?',
          alternativas: [
            AlternativaQuiz(
              'Os isquiotibiais.',
              feedback: 'Os isquiotibiais, atrás da coxa, flexionam o joelho.',
            ),
            AlternativaQuiz(
              'A panturrilha.',
              feedback:
                  'A panturrilha abaixa a ponta do pé e ergue o calcanhar.',
            ),
            AlternativaQuiz('O quadríceps femoral.'),
            AlternativaQuiz(
              'O glúteo máximo.',
              feedback: 'O glúteo máximo leva a coxa para trás.',
            ),
          ],
          indiceCorreta: 2,
          explicacao:
              'O quadríceps femoral fica na frente da coxa e estende o '
              'joelho; os isquiotibiais, atrás, fazem o contrário.',
          fonte: '$_openstax, seção 11.6.',
        ),
      ],
    ),
  ),
  Modulo(
    numero: 3,
    titulo: 'Descanso e recuperação',
    objetivo:
        'Explicar o que é recuperação muscular e por que o descanso faz parte '
        'do exercício.',
    status: StatusModulo.disponivel,
    licoes: [
      Licao(
        id: 'm3-fadiga',
        titulo: 'Por que o músculo cansa',
        objetivo:
            'Descrever o que é fadiga muscular e por que a respiração continua '
            'acelerada depois do esforço.',
        pontoChave:
            'O músculo guarda pouca energia pronta e precisa repô-la o tempo '
            'todo. Na fadiga, ele deixa de responder ao comando de contrair.',
        fonte: '$_openstax, seção 10.3.',
        paginas: [
          PaginaLicao(
            'Pouca energia guardada',
            'O músculo contrai usando uma molécula de energia chamada ATP. '
                'Ele guarda só o bastante para alguns segundos, então precisa '
                'repor o ATP enquanto trabalha.',
          ),
          PaginaLicao(
            'O que é fadiga muscular',
            'Fadiga é quando o músculo não consegue mais contrair em resposta '
                'ao comando do sistema nervoso. A ciência ainda não conhece '
                'todas as causas; a queda na reserva de ATP é uma das ligadas '
                'a ela.',
          ),
          PaginaLicao(
            'Ofegante depois de parar',
            'Depois de um esforço intenso, o corpo ainda precisa de oxigênio '
                'extra para repor a energia. Isso se chama dívida de oxigênio '
                'e explica por que você continua ofegante por um tempo.',
          ),
        ],
      ),
      Licao(
        id: 'm3-recuperacao',
        titulo: 'O que é recuperação muscular',
        objetivo:
            'Explicar como o músculo se repara depois do exercício intenso e '
            'por que ele precisa de tempo para isso.',
        pontoChave:
            'O esforço intenso danifica um pouco as fibras. Na recuperação, o '
            'corpo repara esse dano e acrescenta proteínas: é aí que o músculo '
            'ganha massa.',
        fonte: '$_openstax, seção 10.6.',
        paginas: [
          PaginaLicao(
            'O esforço deixa marcas',
            'Um exercício intenso causa pequenos danos nas fibras do músculo. '
                'Recuperação muscular é o período em que o corpo repara essas '
                'fibras.',
          ),
          PaginaLicao(
            'Reparar e crescer',
            'Durante o reparo, o corpo troca as proteínas danificadas e '
                'acrescenta outras. As fibras ficam mais grossas, e o músculo '
                'aumenta. Esse aumento se chama hipertrofia.',
          ),
          PaginaLicao(
            'Sem tempo, vem a lesão',
            'Sem tempo suficiente para recuperar entre os treinos, podem '
                'surgir lesões por uso excessivo no músculo, no tendão ou no '
                'osso. Carga pesada demais também pode causá-las.',
          ),
        ],
      ),
      Licao(
        id: 'm3-dor',
        titulo: 'Dor: o que é comum e o que não é',
        objetivo:
            'Diferenciar a dor muscular leve de quem está começando de um '
            'desconforto que pede ajuda.',
        pontoChave:
            'Um pouco de dor muscular é normal nas primeiras vezes. Aumente '
            'aos poucos e, se sentir um desconforto anormal, procure uma '
            'Unidade Básica de Saúde.',
        fonte: '$_guia, p. 30 e 31; $_openstax, seção 10.6; $_urgencias.',
        paginas: [
          PaginaLicao(
            'A dor de quem começa',
            'Nas primeiras vezes que você pratica atividade física, é normal '
                'sentir um pouco de dor muscular depois. Os pequenos danos nas '
                'fibras contribuem para essa sensação.',
          ),
          PaginaLicao(
            'Aos poucos',
            'Respeite seus limites e aumente aos poucos a quantidade e a '
                'intensidade da atividade. Fazer o que for possível é melhor '
                'do que não fazer nada.',
          ),
          PaginaLicao(
            'Quando procurar ajuda',
            'Tontura, dor no peito ou outro desconforto anormal não são '
                'cansaço comum: pare e procure a Unidade Básica de Saúde mais '
                'próxima. Dor no peito com suor frio, falta de ar ou sensação '
                'de desmaio é urgência: ligue 192, o SAMU.',
          ),
        ],
      ),
      Licao(
        id: 'm3-sono',
        titulo: 'Sono e água na recuperação',
        objetivo:
            'Relacionar o sono e a água aos cuidados com o corpo antes e '
            'depois da atividade física.',
        pontoChave:
            'No sono profundo, o corpo libera um hormônio que ajuda a reparar '
            'os tecidos. Para adultos, a recomendação é dormir de 7 a 9 horas '
            'por noite.',
        fonte: '$_nhlbi; $_guia, p. 31.',
        paginas: [
          PaginaLicao(
            'O reparo durante o sono',
            'No sono profundo, o corpo libera um hormônio que ajuda a reparar '
                'células e tecidos e contribui para a massa muscular.',
          ),
          PaginaLicao(
            'Quanto dormir',
            'Especialistas recomendam que adultos durmam de 7 a 9 horas por '
                'noite. Dormir pouco deixa a reação mais lenta e atrapalha a '
                'atenção, o que também importa na hora de se exercitar.',
          ),
          PaginaLicao(
            'Água antes, durante e depois',
            'Beba água antes, durante e depois da atividade física. Uma '
                'alimentação adequada e saudável, sempre que possível, também '
                'faz parte do cuidado.',
          ),
        ],
      ),
    ],
    desafio: DesafioMemoria(
      id: 'm3-desafio-memoria',
      titulo: 'Jogo da memória',
      conquista: Conquista.jogoSecreto3,
      objetivo:
          'Associar os conceitos de cansaço, recuperação e cuidado com o corpo '
          'às suas descrições.',
      fonte: '$_openstax, seções 10.3 e 10.6; $_guia, p. 30 e 31; $_nhlbi.',
      fases: [
        FaseMemoria(
          titulo: 'O cansaço',
          pares: [
            ParMemoria(
              conceito: 'ATP',
              descricao: 'Molécula de energia que o músculo usa para contrair',
              explicacao:
                  'O músculo guarda ATP só para alguns segundos e precisa '
                  'repô-lo enquanto trabalha.',
              licaoId: 'm3-fadiga',
            ),
            ParMemoria(
              conceito: 'Fadiga muscular',
              descricao: 'O músculo não responde mais ao comando de contrair',
              explicacao:
                  'A ciência ainda não conhece todas as causas da fadiga; a '
                  'queda na reserva de energia é uma das ligadas a ela.',
              licaoId: 'm3-fadiga',
            ),
            ParMemoria(
              conceito: 'Dívida de oxigênio',
              descricao: 'Mantém você ofegante depois do esforço intenso',
              explicacao:
                  'O corpo ainda precisa de oxigênio extra para repor a '
                  'energia usada.',
              licaoId: 'm3-fadiga',
            ),
          ],
        ),
        FaseMemoria(
          titulo: 'A recuperação',
          pares: [
            ParMemoria(
              conceito: 'Recuperação muscular',
              descricao: 'Período em que o corpo repara as fibras do músculo',
              explicacao:
                  'O exercício intenso causa pequenos danos nas fibras, e o '
                  'corpo precisa de tempo para repará-los.',
              licaoId: 'm3-recuperacao',
            ),
            ParMemoria(
              conceito: 'Hipertrofia',
              descricao: 'Aumento do músculo, com fibras mais grossas',
              explicacao:
                  'No reparo, o corpo acrescenta proteínas às fibras, e o '
                  'músculo ganha massa.',
              licaoId: 'm3-recuperacao',
            ),
            ParMemoria(
              conceito: 'Lesão por uso excessivo',
              descricao: 'Pode surgir sem descanso entre os treinos',
              explicacao:
                  'Ela pode atingir o músculo, o tendão ou o osso. Carga '
                  'pesada demais também pode causá-la.',
              licaoId: 'm3-recuperacao',
            ),
            ParMemoria(
              conceito: 'Progressão',
              descricao: 'Aumentar aos poucos a quantidade e a intensidade',
              explicacao:
                  'Respeitar os próprios limites faz parte: fazer o que for '
                  'possível é melhor do que não fazer nada.',
              licaoId: 'm3-dor',
            ),
          ],
        ),
        FaseMemoria(
          titulo: 'O cuidado',
          pares: [
            ParMemoria(
              conceito: 'Dor leve',
              descricao: 'Normal nas primeiras vezes que você se exercita',
              explicacao:
                  'Os pequenos danos nas fibras contribuem para essa dor.',
              licaoId: 'm3-dor',
            ),
            ParMemoria(
              conceito: 'Desconforto anormal',
              descricao: 'Sinal para parar e procurar atendimento de saúde',
              explicacao:
                  'Dor no peito e tontura são exemplos: não são cansaço comum.',
              licaoId: 'm3-dor',
            ),
            ParMemoria(
              conceito: 'Sono profundo',
              descricao: 'Nele, um hormônio ajuda a reparar os tecidos',
              explicacao:
                  'Esse hormônio também contribui para a massa '
                  'muscular.',
              licaoId: 'm3-sono',
            ),
            ParMemoria(
              conceito: '7 a 9 horas',
              descricao: 'Sono recomendado por noite para adultos',
              explicacao:
                  'Dormir pouco deixa a reação mais lenta e atrapalha a '
                  'atenção.',
              licaoId: 'm3-sono',
            ),
            ParMemoria(
              conceito: 'Água',
              descricao: 'Para beber antes, durante e depois da atividade',
              explicacao:
                  'O Guia de Atividade Física recomenda os três momentos.',
              licaoId: 'm3-sono',
            ),
          ],
        ),
      ],
    ),
    quiz: QuizModulo(
      id: 'm3-quiz',
      titulo: 'Quiz do módulo 3',
      objetivo:
          'Verificar a compreensão da fadiga, da recuperação muscular e dos '
          'cuidados com o corpo depois da atividade física.',
      minimoAcertos: 4,
      perguntas: [
        PerguntaQuiz(
          id: 'm3-q1',
          licaoRelacionadaId: 'm3-fadiga',
          enunciado: 'O que é fadiga muscular?',
          alternativas: [
            AlternativaQuiz(
              'O aumento do tamanho do músculo.',
              feedback: 'O aumento do músculo se chama hipertrofia.',
            ),
            AlternativaQuiz(
              'A dor que aparece depois do exercício.',
              feedback:
                  'A dor pode vir depois, mas a fadiga é a perda da resposta '
                  'do músculo.',
            ),
            AlternativaQuiz(
              'Quando o músculo não consegue mais contrair em resposta ao '
              'comando nervoso.',
            ),
          ],
          indiceCorreta: 2,
          explicacao:
              'Na fadiga, o músculo deixa de responder ao comando de contrair. '
              'A queda na reserva de energia é um dos fatores ligados a ela.',
          fonte: '$_openstax, seção 10.3.',
        ),
        PerguntaQuiz(
          id: 'm3-q2',
          licaoRelacionadaId: 'm3-fadiga',
          enunciado:
              'Você correu para pegar o ônibus, já se sentou e continua '
              'ofegante. Por quê?',
          alternativas: [
            AlternativaQuiz(
              'O corpo ainda precisa de oxigênio extra para repor a energia.',
            ),
            AlternativaQuiz(
              'O músculo está aumentando de tamanho naquele momento.',
              feedback:
                  'O aumento do músculo depende do reparo das fibras, que leva '
                  'tempo.',
            ),
            AlternativaQuiz(
              'Os músculos das pernas continuam correndo.',
              feedback: 'Sentado, as pernas já pararam de fazer o esforço.',
            ),
          ],
          indiceCorreta: 0,
          explicacao:
              'É a dívida de oxigênio: a respiração fica acelerada por um '
              'tempo, até o corpo repor o que usou no esforço.',
          fonte: '$_openstax, seção 10.3.',
        ),
        PerguntaQuiz(
          id: 'm3-q3',
          licaoRelacionadaId: 'm3-recuperacao',
          enunciado: 'Quando o músculo ganha massa?',
          alternativas: [
            AlternativaQuiz(
              'Durante o esforço, enquanto as fibras são danificadas.',
              feedback: 'O esforço é só o começo do processo.',
            ),
            AlternativaQuiz(
              'Durante a recuperação, enquanto as fibras são reparadas.',
            ),
            AlternativaQuiz(
              'Só quando a pessoa sente muita dor.',
              feedback:
                  'Sentir muita dor não é condição para o músculo '
                  'ganhar massa.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'No reparo, o corpo troca as proteínas danificadas e acrescenta '
              'outras. Por isso o descanso faz parte do exercício.',
          fonte: '$_openstax, seção 10.6.',
        ),
        PerguntaQuiz(
          id: 'm3-q4',
          licaoRelacionadaId: 'm3-dor',
          enunciado:
              'Durante uma caminhada, uma pessoa sente dor no peito e tontura. '
              'O que ela deve fazer?',
          alternativas: [
            AlternativaQuiz(
              'Continuar, porque dor é normal para quem está começando.',
              feedback:
                  'O normal no começo é um pouco de dor muscular, não dor no '
                  'peito.',
            ),
            AlternativaQuiz(
              'Aumentar a intensidade para o corpo se acostumar.',
              feedback:
                  'Um desconforto anormal não se resolve com mais '
                  'esforço.',
            ),
            AlternativaQuiz('Parar e procurar atendimento de saúde.'),
          ],
          indiceCorreta: 2,
          explicacao:
              'Dor no peito e tontura não são cansaço comum. Se vierem com '
              'suor frio, falta de ar ou sensação de desmaio, é urgência: '
              'ligue 192, o SAMU.',
          fonte: '$_guia, p. 10 e 31; $_urgencias.',
        ),
        PerguntaQuiz(
          id: 'm3-q5',
          licaoRelacionadaId: 'm3-sono',
          enunciado: 'Como o sono ajuda na recuperação?',
          alternativas: [
            AlternativaQuiz(
              'No sono profundo, o corpo libera um hormônio que ajuda a '
              'reparar os tecidos.',
            ),
            AlternativaQuiz(
              'O sono substitui a água e a alimentação.',
              feedback: 'Os três fazem parte do cuidado com o corpo.',
            ),
            AlternativaQuiz(
              'Ele só importa para crianças em crescimento.',
              feedback: 'Adultos também precisam: de 7 a 9 horas por noite.',
            ),
          ],
          indiceCorreta: 0,
          explicacao:
              'O hormônio liberado no sono profundo ajuda a reparar células e '
              'tecidos em todas as idades.',
          fonte: '$_nhlbi.',
        ),
      ],
    ),
  ),
  Modulo(
    numero: 4,
    titulo: 'Segurança no exercício',
    objetivo:
        'Reconhecer os cuidados que deixam o exercício mais seguro e os sinais '
        'de que é hora de parar.',
    status: StatusModulo.disponivel,
    licoes: [
      Licao(
        id: 'm4-preparo',
        titulo: 'Começar e terminar devagar',
        objetivo: 'Explicar para que servem o aquecimento e a desaceleração.',
        pontoChave:
            'Comece devagar para aquecer os músculos e diminua o ritmo aos '
            'poucos antes de parar. Alongar não substitui o aquecimento.',
        fonte: '$_medlineLesoes.',
        paginas: [
          PaginaLicao(
            'Aquecer',
            'Aquecer é começar devagar nos primeiros minutos e só depois '
                'acelerar. O sangue circula mais, os músculos esquentam e o '
                'risco de lesão diminui. Antes de correr, por exemplo, dá para '
                'caminhar em ritmo rápido.',
          ),
          PaginaLicao(
            'Alongar não é aquecer',
            'O alongamento ajuda a manter a flexibilidade, mas não se sabe ao '
                'certo se ele evita lesões. E não se deve alongar o músculo '
                'frio: deixe para depois do aquecimento ou para o fim.',
          ),
          PaginaLicao(
            'Desacelerar',
            'No fim, diminua o ritmo aos poucos, em vez de parar de repente. '
                'Assim, os batimentos do coração e a temperatura do corpo '
                'voltam ao normal.',
          ),
        ],
      ),
      Licao(
        id: 'm4-tecnica',
        titulo: 'Técnica, respiração e esforço',
        objetivo:
            'Identificar hábitos que aumentam o risco de lesão e como '
            'corrigi-los.',
        pontoChave:
            'Aprenda o movimento com quem sabe, respire livremente e não '
            'aumente os dias, o tempo e o esforço de uma vez só.',
        fonte: '$_medlineLesoes; $_guia, p. 31.',
        paginas: [
          PaginaLicao(
            'Como as lesões acontecem',
            'Exercitar-se é seguro para quase todo mundo, mas alguns hábitos '
                'aumentam o risco de lesão: pular o aquecimento, fazer o '
                'movimento do jeito errado, repetir sempre o mesmo movimento, '
                'não descansar e exagerar no esforço.',
          ),
          PaginaLicao(
            'Técnica e respiração',
            'Quem está começando pode pedir a um profissional que mostre o '
                'jeito certo de cada movimento. Durante o exercício, respire '
                'livremente: evite prender a respiração.',
          ),
          PaginaLicao(
            'Uma mudança por vez',
            'Dá para progredir em três coisas: os dias de exercício, o tempo e '
                'o esforço. Evite aumentar as três de uma vez. O caminho é '
                'avançar aos poucos.',
          ),
        ],
      ),
      Licao(
        id: 'm4-ambiente',
        titulo: 'Equipamento, lugar e calor',
        objetivo:
            'Reconhecer os cuidados com o equipamento, o lugar e o calor.',
        pontoChave:
            'Confira o equipamento, escolha um lugar seguro e iluminado e, no '
            'calor, beba água e evite o sol das 10 às 16 horas.',
        fonte: '$_medlineLesoes; $_guia, p. 31; $_insolacao.',
        paginas: [
          PaginaLicao(
            'Equipamento certo',
            'Se possível, use roupas leves e calçados confortáveis. Capacete, '
                'joelheira e aparelhos precisam servir em você, estar em bom '
                'estado e ser usados do jeito certo.',
          ),
          PaginaLicao(
            'Lugar seguro',
            'Procure lugares seguros e iluminados. Ao ar livre, proteja-se com '
                'boné, camisa de manga longa e protetor solar, se possível.',
          ),
          PaginaLicao(
            'Cuidado com o calor',
            'Evite o sol entre 10 e 16 horas e beba água antes, durante e '
                'depois. Sol e calor demais podem causar insolação, que dá dor '
                'de cabeça, tontura, pele muito quente e confusão. É uma '
                'emergência.',
          ),
        ],
      ),
      Licao(
        id: 'm4-sinais',
        titulo: 'Sinais para parar',
        objetivo:
            'Diferenciar o esforço esperado dos sinais que pedem para parar e '
            'buscar ajuda.',
        pontoChave:
            'Respirar mais rápido é esperado. Com dor, tontura ou enjoo, pare. '
            'Dor no peito com suor frio, falta de ar ou desmaio é urgência: '
            'ligue 192, o SAMU.',
        fonte:
            '$_guia, p. 8 e 10; $_urgencias; $_medlineLesoes; $_medlineCalor.',
        paginas: [
          PaginaLicao(
            'O que é esperado',
            'No esforço, o coração bate mais rápido e a respiração acelera. '
                'Quanto maior a intensidade, mais isso acontece. Se você se '
                'sente bem, está dentro do esperado. Respeite os seus limites.',
          ),
          PaginaLicao(
            'Quando parar',
            'Enjoo, tontura, dor durante o exercício, suor excessivo ou outro '
                'desconforto são avisos do corpo. Pare a atividade e procure '
                'um profissional de saúde para ver se está tudo bem.',
          ),
          PaginaLicao(
            'Dor no peito é urgência',
            'Dor no peito com suor frio, palidez, falta de ar ou sensação de '
                'desmaio pode ser um infarto. Ligue 192, o SAMU: a ligação é '
                'gratuita e funciona 24 horas por dia.',
          ),
          PaginaLicao(
            'Outras urgências',
            'Desmaio e confusão também pedem o 192. Uma articulação fora do '
                'lugar, ou um estalo que impede o movimento, precisa de '
                'atendimento na hora.',
          ),
        ],
      ),
    ],
    desafio: DesafioSemaforo(
      id: 'm4-desafio-semaforo',
      titulo: 'Semáforo da segurança',
      conquista: Conquista.jogoSecreto4,
      objetivo:
          'Decidir, em situações de exercício, se dá para seguir, se falta '
          'ajustar algo ou se é hora de parar.',
      fonte:
          'Guia de Atividade Física (2021), p. 8, 10 e 31; MedlinePlus (2025 e '
          '2026); Biblioteca Virtual em Saúde (2013); Ministério da Saúde '
          '(2026). A referência completa está em cada lição.',
      fases: [
        FaseSemaforo(
          cenario: Cenario.rua,
          situacoes: [
            SituacaoSeguranca(
              texto:
                  'Antes de correr, você caminha em ritmo rápido por alguns '
                  'minutos.',
              sinal: Sinal.siga,
              dica: 'Pense no que os músculos precisam antes do esforço forte.',
              explicacao:
                  'Isso é aquecer: começar devagar prepara os músculos e ajuda '
                  'a evitar lesões.',
              licaoId: 'm4-preparo',
            ),
            SituacaoSeguranca(
              texto:
                  'No fim da pedalada, você diminui o ritmo aos poucos antes '
                  'de parar.',
              sinal: Sinal.siga,
              dica: 'Pense em como o coração volta ao ritmo normal.',
              explicacao:
                  'Desacelerar ajuda os batimentos e a temperatura do corpo a '
                  'voltarem ao normal.',
              licaoId: 'm4-preparo',
            ),
            SituacaoSeguranca(
              texto: 'São 13 horas, o sol está forte e você esqueceu a água.',
              sinal: Sinal.ajuste,
              dica: 'Repare no horário e no que ficou em casa.',
              explicacao:
                  'Evite o sol entre 10 e 16 horas e leve água para antes, '
                  'durante e depois.',
              licaoId: 'm4-ambiente',
            ),
            SituacaoSeguranca(
              texto:
                  'A fivela do capacete quebrou, mas você quer pedalar assim '
                  'mesmo.',
              sinal: Sinal.ajuste,
              dica: 'Repare no estado do equipamento.',
              explicacao:
                  'O equipamento de segurança precisa estar em bom estado. '
                  'Conserte ou troque o capacete antes de pedalar.',
              licaoId: 'm4-ambiente',
            ),
            SituacaoSeguranca(
              texto: 'No meio da caminhada, você sente tontura e enjoo.',
              sinal: Sinal.pare,
              dica: 'Pergunte-se se isso é cansaço comum.',
              explicacao:
                  'Tontura e enjoo são avisos do corpo. Pare e procure um '
                  'profissional de saúde.',
              licaoId: 'm4-sinais',
            ),
            SituacaoSeguranca(
              texto: 'Você cai na corrida, e o punho parece fora do lugar.',
              sinal: Sinal.pare,
              dica: 'Pergunte-se se um punho assim melhora sem atendimento.',
              explicacao:
                  'Uma articulação que parece fora do lugar precisa de '
                  'atendimento na hora.',
              licaoId: 'm4-sinais',
            ),
          ],
        ),
        FaseSemaforo(
          cenario: Cenario.academia,
          situacoes: [
            SituacaoSeguranca(
              texto:
                  'É a sua primeira vez no aparelho, e você pede a um '
                  'profissional que mostre o movimento.',
              sinal: Sinal.siga,
              dica: 'Pense em quem pode ensinar o jeito certo.',
              explicacao:
                  'Aprender o jeito certo de fazer o movimento ajuda a evitar '
                  'lesões.',
              licaoId: 'm4-tecnica',
            ),
            SituacaoSeguranca(
              texto:
                  'Você já regulou o aparelho para o seu tamanho e conferiu se '
                  'ele está firme.',
              sinal: Sinal.siga,
              dica: 'Pense no que um equipamento seguro precisa ter.',
              explicacao:
                  'O aparelho serve em você e está em bom estado: é o que se '
                  'espera de um equipamento seguro.',
              licaoId: 'm4-ambiente',
            ),
            SituacaoSeguranca(
              texto: 'Você percebe que prende a respiração a cada repetição.',
              sinal: Sinal.ajuste,
              dica: 'Repare no jeito de respirar.',
              explicacao:
                  'Respire livremente durante o movimento. O Guia orienta a '
                  'não prender a respiração.',
              licaoId: 'm4-tecnica',
            ),
            SituacaoSeguranca(
              texto:
                  'Nesta semana, você quer treinar mais dias, por mais tempo e '
                  'com mais esforço.',
              sinal: Sinal.ajuste,
              dica: 'Conte quantas coisas mudam de uma vez.',
              explicacao:
                  'Evite aumentar os dias, o tempo e o esforço juntos. Mude '
                  'uma coisa por vez.',
              licaoId: 'm4-tecnica',
            ),
            SituacaoSeguranca(
              texto:
                  'Um colega para de repente, com dor no peito, suor frio e '
                  'falta de ar.',
              sinal: Sinal.pare,
              dica: 'Pergunte-se se esses sinais são de cansaço comum.',
              explicacao:
                  'Pode ser um infarto. Ligue 192, o SAMU: os primeiros '
                  'minutos são fundamentais.',
              licaoId: 'm4-sinais',
            ),
            SituacaoSeguranca(
              texto:
                  'Você ouve um estalo no joelho e não consegue mais apoiar a '
                  'perna.',
              sinal: Sinal.pare,
              dica: 'Repare que a perna deixou de funcionar como antes.',
              explicacao:
                  'Um estalo que impede o movimento precisa de atendimento na '
                  'hora.',
              licaoId: 'm4-sinais',
            ),
          ],
        ),
        FaseSemaforo(
          cenario: Cenario.jogo,
          situacoes: [
            SituacaoSeguranca(
              texto:
                  'Você corre atrás da bola, respira mais rápido e se sente '
                  'bem.',
              sinal: Sinal.siga,
              dica: 'Pense no que é esperado durante o esforço.',
              explicacao:
                  'No esforço, a respiração e o coração aceleram. Se você se '
                  'sente bem, é o esperado.',
              licaoId: 'm4-sinais',
            ),
            SituacaoSeguranca(
              texto:
                  'O jogo é às 18 horas, numa quadra iluminada, e todo mundo '
                  'levou água.',
              sinal: Sinal.siga,
              dica: 'Confira o horário, o lugar e a água.',
              explicacao:
                  'Fora das horas mais quentes, com luz e com água, está tudo '
                  'certo para jogar.',
              licaoId: 'm4-ambiente',
            ),
            SituacaoSeguranca(
              texto:
                  'Vocês se atrasaram e querem entrar correndo, sem aquecer.',
              sinal: Sinal.ajuste,
              dica: 'Repare no que vocês querem pular.',
              explicacao:
                  'Mesmo com atraso, comecem devagar nos primeiros minutos e '
                  'acelerem depois.',
              licaoId: 'm4-preparo',
            ),
            SituacaoSeguranca(
              texto:
                  'A luz da quadra queimou, e alguém sugere jogar no escuro.',
              sinal: Sinal.ajuste,
              dica: 'Repare no lugar, e não nas pessoas.',
              explicacao:
                  'O Guia orienta a procurar lugares seguros e iluminados. '
                  'Mudem de quadra ou de horário.',
              licaoId: 'm4-ambiente',
            ),
            SituacaoSeguranca(
              texto:
                  'Faz muito calor, e uma pessoa do time fica confusa, com a '
                  'pele muito quente.',
              sinal: Sinal.pare,
              dica: 'Lembre o que o calor demais pode causar.',
              explicacao:
                  'Podem ser sinais de insolação, uma emergência. Levem a '
                  'pessoa para um lugar fresco e liguem 192.',
              licaoId: 'm4-ambiente',
            ),
            SituacaoSeguranca(
              texto: 'No meio da partida, alguém do time desmaia.',
              sinal: Sinal.pare,
              dica: 'Pergunte-se se desmaiar é cansaço comum.',
              explicacao:
                  'Desmaio é urgência. Parem o jogo e liguem 192, o SAMU.',
              licaoId: 'm4-sinais',
            ),
          ],
        ),
      ],
    ),
    quiz: QuizModulo(
      id: 'm4-quiz',
      titulo: 'Quiz do módulo 4',
      objetivo:
          'Verificar a compreensão dos cuidados antes e durante o exercício e '
          'dos sinais de que é hora de parar.',
      minimoAcertos: 4,
      perguntas: [
        PerguntaQuiz(
          id: 'm4-q1',
          licaoRelacionadaId: 'm4-preparo',
          enunciado: 'Qual destas opções é um aquecimento antes de correr?',
          alternativas: [
            AlternativaQuiz(
              'Correr o mais rápido possível nos primeiros minutos.',
              feedback:
                  'Isso já é o esforço forte. O aquecimento vem antes dele.',
            ),
            AlternativaQuiz('Caminhar em ritmo rápido por alguns minutos.'),
            AlternativaQuiz(
              'Alongar os músculos ainda frios.',
              feedback:
                  'Alongar não é aquecer, e o músculo frio não deve ser '
                  'alongado.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'Começar devagar e só depois acelerar aquece os músculos e ajuda '
              'a evitar lesões.',
          fonte: '$_medlineLesoes.',
        ),
        PerguntaQuiz(
          id: 'm4-q2',
          licaoRelacionadaId: 'm4-tecnica',
          enunciado:
              'Uma pessoa prende a respiração toda vez que levanta o peso. O '
              'que ela deve corrigir?',
          alternativas: [
            AlternativaQuiz('A respiração: o certo é respirar livremente.'),
            AlternativaQuiz(
              'O peso: ela deve usar uma carga maior.',
              feedback:
                  'Mais carga aumenta o esforço e não corrige a respiração.',
            ),
            AlternativaQuiz(
              'Nada: prender a respiração protege o músculo.',
              feedback: 'O Guia orienta o contrário: não prender a respiração.',
            ),
          ],
          indiceCorreta: 0,
          explicacao:
              'Durante a atividade física, a respiração deve ser livre, sem '
              'prender.',
          fonte: '$_guia, p. 31.',
        ),
        PerguntaQuiz(
          id: 'm4-q3',
          licaoRelacionadaId: 'm4-tecnica',
          enunciado: 'Qual plano segue a ideia de avançar aos poucos?',
          alternativas: [
            AlternativaQuiz(
              'Treinar mais dias, por mais tempo e com mais esforço na mesma '
              'semana.',
              feedback: 'Aumentar as três coisas juntas é exagerar no esforço.',
            ),
            AlternativaQuiz(
              'Repetir sempre o mesmo movimento, sem descanso.',
              feedback: 'Repetir sem descansar é uma das causas de lesão.',
            ),
            AlternativaQuiz(
              'Aumentar só o tempo e manter os dias e o esforço.',
            ),
          ],
          indiceCorreta: 2,
          explicacao:
              'Evite aumentar os dias, o tempo e o esforço ao mesmo tempo. '
              'Mude uma coisa por vez.',
          fonte: '$_medlineLesoes.',
        ),
        PerguntaQuiz(
          id: 'm4-q4',
          licaoRelacionadaId: 'm4-ambiente',
          enunciado:
              'Faz muito calor, e o treino é ao ar livre. Qual cuidado está '
              'certo?',
          alternativas: [
            AlternativaQuiz(
              'Treinar ao meio-dia e beber água só no fim.',
              feedback:
                  'Meio-dia está entre as horas mais quentes, e a água também '
                  'vale antes e durante.',
            ),
            AlternativaQuiz(
              'Treinar antes das 10 ou depois das 16 horas e levar água.',
            ),
            AlternativaQuiz(
              'Usar roupa pesada para suar mais.',
              feedback: 'No calor, o indicado são roupas leves e claras.',
            ),
          ],
          indiceCorreta: 1,
          explicacao:
              'Evitar as horas mais quentes, beber água e usar roupas leves '
              'ajuda a prevenir a insolação.',
          fonte: '$_insolacao; $_guia, p. 31.',
        ),
        PerguntaQuiz(
          id: 'm4-q5',
          licaoRelacionadaId: 'm4-sinais',
          enunciado:
              'No treino, um colega sente dor no peito, com suor frio e falta '
              'de ar. O que fazer?',
          alternativas: [
            AlternativaQuiz('Ligar para o SAMU, no 192.'),
            AlternativaQuiz(
              'Pedir que ele diminua o ritmo e continue.',
              feedback:
                  'Não é hora de continuar: esses sinais podem ser de um '
                  'infarto.',
            ),
            AlternativaQuiz(
              'Esperar até o dia seguinte para ver se passa.',
              feedback:
                  'No infarto, o atendimento nos primeiros minutos é '
                  'fundamental.',
            ),
          ],
          indiceCorreta: 0,
          explicacao:
              'Esses sinais podem ser de um infarto, que é uma emergência. A '
              'ligação para o 192 é gratuita.',
          fonte: '$_urgencias.',
        ),
      ],
    ),
  ),
];
