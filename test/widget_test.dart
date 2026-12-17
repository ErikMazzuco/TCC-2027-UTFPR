import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plataforma_fitness/app.dart';
import 'package:plataforma_fitness/dados/banco/banco.dart';
import 'package:plataforma_fitness/dados/conquistas_repositorio.dart';
import 'package:plataforma_fitness/dados/contas_repositorio.dart';
import 'package:plataforma_fitness/dados/progresso_repositorio.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/rede_social.dart';
import 'package:plataforma_fitness/interface/inicio/detalhes_modulo.dart';
import 'package:plataforma_fitness/interface/onboarding/tela_onboarding.dart';
import 'package:plataforma_fitness/interface/perfil/foto.dart';
import 'package:plataforma_fitness/interface/perfil/tela_editar_perfil.dart';

late Banco banco;
late ContasRepositorio contas;
late ConquistasRepositorio conquistas;
late ProgressoRepositorio progresso;

Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

Finder aba(String rotulo) => find.descendant(
  of: find.byType(NavigationBar),
  matching: find.text(rotulo),
);

/// Espera o banco e o hash da senha, que rodam fora do relógio do teste.
Future<void> esperar(WidgetTester tester, Finder alvo) async {
  for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  expect(alvo, findsOneWidget);
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
  await tester.tap(alvo);
  await tester.pump();
}

Future<void> abrir(WidgetTester tester) async {
  await tester.pumpWidget(
    App(
      key: UniqueKey(),
      contas: contas,
      conquistas: conquistas,
      progresso: progresso,
    ),
  );
}

Future<void> pularOnboardingSeNecessario(WidgetTester tester) async {
  for (var i = 0; i < 300; i++) {
    if (find.text('Pular').evaluate().isNotEmpty ||
        find.text('Primeira vez aqui?').evaluate().isNotEmpty) {
      break;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  if (find.text('Pular').evaluate().isNotEmpty) {
    await tocar(tester, find.text('Pular'));
    await esperar(tester, find.text('Primeira vez aqui?'));
  }
}

Future<void> abrirCriarConta(WidgetTester tester) async {
  await abrir(tester);
  await pularOnboardingSeNecessario(tester);
  await tocar(tester, find.widgetWithText(OutlinedButton, 'Criar conta'));
  await tester.pumpAndSettle();
}

Future<void> criarAna(
  WidgetTester tester, {
  String repetir = 'senha-a1',
  bool aceitarLgpd = true,
}) async {
  await abrirCriarConta(tester);
  await tester.enterText(campo('Nome'), 'Ana Lima');
  await tester.enterText(campo('E-mail'), 'ana@email.com');
  await tester.enterText(campo('Senha'), 'senha-a1');
  await tester.enterText(campo('Repita a senha'), repetir);
  if (aceitarLgpd) {
    await tocar(tester, find.byType(Checkbox));
  }
  await tocar(tester, find.widgetWithText(FilledButton, 'Criar conta'));
}

/// O find.byTooltip do flutter_test procura o Tooltip do pacote material do
/// Flutter; o app usa o do material_ui.
Finder dica(String mensagem) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == mensagem,
);

Future<void> irParaTrilha(WidgetTester tester) async {
  await tester.tap(aba('Trilha'));
  await tester.pumpAndSettle();
}

Future<void> irParaPerfil(WidgetTester tester) async {
  await tester.tap(aba('Perfil'));
  await tester.pumpAndSettle();
}

Future<void> irParaTrofeus(WidgetTester tester) async {
  await tester.tap(aba('Troféus'));
  await tester.pumpAndSettle();
}

Future<void> irParaInicio(WidgetTester tester) async {
  await tester.tap(aba('Início'));
  await tester.pumpAndSettle();
}

Future<void> sair(WidgetTester tester) async {
  await irParaPerfil(tester);
  await tocar(tester, find.text('Sair da conta'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextButton, 'Sair'));
  await esperar(tester, find.text('Primeira vez aqui?'));
}

/// Passa por todas as páginas da lição aberta e conclui.
Future<void> concluirLicao(WidgetTester tester) async {
  while (find.text('Continuar').evaluate().isNotEmpty) {
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Concluir lição'));
}

Future<void> concluirTodasLicoesModulo1(WidgetTester tester) async {
  final modulo1 = trilhaInicial.first;
  for (final (i, licao) in modulo1.licoes.indexed) {
    await tocar(tester, find.text(licao.titulo));
    await tester.pumpAndSettle();
    await concluirLicao(tester);
    await esperar(tester, find.text('${i + 1} de 5 lições concluídas'));
  }
}

/// Responde todas as perguntas do quiz; quando [errarPrimeira] é verdadeiro,
/// erra deliberadamente a pergunta 1 e acerta as demais (4/5).
Future<void> responderQuizModulo1(
  WidgetTester tester, {
  bool errarPrimeira = false,
}) async {
  final quiz = trilhaInicial.first.quiz!;
  for (final (i, pergunta) in quiz.perguntas.indexed) {
    final indice = errarPrimeira && i == 0
        ? (pergunta.indiceCorreta == 0 ? 1 : 0)
        : pergunta.indiceCorreta;
    await tocar(tester, find.text(pergunta.alternativas[indice].texto));
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Confirmar resposta'));
    await tester.pumpAndSettle();

    if (errarPrimeira && i == 0) {
      expect(find.text('Vamos revisar este conceito'), findsOneWidget);
    } else {
      expect(find.text('Resposta correta!'), findsOneWidget);
    }

    final rotuloAvancar = i == quiz.perguntas.length - 1
        ? 'Ver resultado'
        : 'Próxima pergunta';
    await tocar(tester, find.text(rotuloAvancar));
    await tester.pumpAndSettle();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    addTearDown(banco.close);
    contas = ContasRepositorio(banco);
    conquistas = ConquistasRepositorio(banco);
    progresso = ProgressoRepositorio(banco);
  });

  testWidgets(
    'primeiro acesso exibe onboarding completo, cabe em celular pequeno e não repete',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await abrir(tester);
      await esperar(tester, find.text('Aprendizado conceitual'));

      await tocar(tester, find.text('Próximo'));
      await esperar(tester, find.text('Gamificação no seu ritmo'));

      await tocar(tester, find.text('Próximo'));
      await esperar(tester, find.text('Funciona sem internet · LGPD'));
      await tocar(tester, find.text('Começar'));
      await esperar(tester, find.text('Primeira vez aqui?'));

      // Reabrir vai direto ao login, sem repetir onboarding.
      await abrir(tester);
      await esperar(tester, find.text('Primeira vez aqui?'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'criar conta leva ao início com navegação livre entre Início, Trilha, Troféus e Perfil',
    (tester) async {
      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));

      expect(find.text('Nível 1'), findsOneWidget);
      expect(find.text('Módulo 1'), findsOneWidget);
      expect(find.text('Módulo 2'), findsOneWidget);
      expect(
        find.text('Abre com a aprovação no quiz do módulo 1'),
        findsOneWidget,
      );

      // Entra na trilha pelo botão do Dashboard e volta pelo botão Voltar.
      await tocar(tester, find.text('Ver trilha'));
      await esperar(tester, find.text('Comece aqui'));
      await tester.tap(find.byTooltip('Voltar ao início'));
      await esperar(tester, find.text('Olá, Ana!'));

      // Navegação direta pelas abas inferiores.
      await irParaTrilha(tester);
      expect(find.text('Comece aqui'), findsOneWidget);
      await irParaTrofeus(tester);
      expect(find.text('0 de 16 conquistados'), findsOneWidget);
      await irParaPerfil(tester);
      expect(find.text('Ana Lima'), findsOneWidget);
      await irParaInicio(tester);
      expect(find.text('Olá, Ana!'), findsOneWidget);
    },
  );

  testWidgets(
    'criar conta aponta campos inválidos e exige consentimento LGPD',
    (tester) async {
      await abrirCriarConta(tester);
      await tester.enterText(campo('E-mail'), 'ana');
      await tester.enterText(campo('Senha'), 'curta');
      await tocar(tester, find.widgetWithText(FilledButton, 'Criar conta'));
      await tester.pumpAndSettle();

      expect(find.text('Digite seu nome'), findsOneWidget);
      expect(find.textContaining('Confira o e-mail'), findsOneWidget);
      expect(find.text('Use pelo menos 8 caracteres'), findsOneWidget);
      expect(find.text('As senhas não são iguais'), findsOneWidget);
      expect(
        find.textContaining('Aceite o Aviso de Privacidade (LGPD)'),
        findsOneWidget,
      );

      // Permite ler o Aviso de Privacidade completo antes de aceitar.
      await tocar(tester, find.text('Ler Aviso de Privacidade'));
      await esperar(tester, find.text('Aviso de Privacidade'));
      expect(find.textContaining('Lei nº 13.709/2018'), findsOneWidget);
    },
  );

  testWidgets('sair, errar a senha e entrar de novo', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await sair(tester);

    // O e-mail já vem preenchido depois de sair.
    expect(find.text('ana@email.com'), findsOneWidget);
    await tester.enterText(campo('Senha'), 'errada');
    await tocar(tester, find.widgetWithText(FilledButton, 'Entrar'));
    await esperar(tester, find.text('Senha incorreta.'));

    await tester.enterText(campo('Senha'), 'senha-a1');
    await tocar(tester, find.widgetWithText(FilledButton, 'Entrar'));
    await esperar(tester, find.text('Olá, Ana!'));
  });

  testWidgets('quem já entrou não vê o login ao reabrir', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));

    await abrir(tester);
    await esperar(tester, find.text('Olá, Ana!'));
  });

  testWidgets(
    'módulo 1 abre detalhes com aviso educativo e módulo 2 bloqueado',
    (tester) async {
      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));

      // O módulo 2 abre os detalhes, mas avisa que espera o quiz do 1, e
      // não dá o troféu de chegada.
      await tocar(tester, find.text('Grupos musculares'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Este módulo abre quando você for aprovado'),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.textContaining('Troféu conquistado'), findsNothing);

      await tocar(tester, find.text('Módulo 1'));
      await tester.pumpAndSettle();
      expect(find.text('Objetivo'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DetalhesModulo),
          matching: find.textContaining('Não substitui a orientação'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('telas de acesso cabem em celular pequeno', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await criarAna(tester, repetir: 'diferente');
    await tester.pumpAndSettle();
    expect(find.text('As senhas não são iguais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'apresentação conta onde ficam os dados, com e sem conta online',
    (tester) async {
      for (final online in [true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: TelaOnboarding(aoConcluir: () {}, contaOnline: online),
          ),
        );
        await tocar(tester, find.text('Próximo'));
        await tocar(tester, find.text('Próximo'));
        await tester.pumpAndSettle();
        expect(find.text('Funciona sem internet · LGPD'), findsOneWidget);
        expect(
          find.textContaining('servidor no Brasil'),
          online ? findsOneWidget : findsNothing,
        );
        expect(find.textContaining('sem envio a servidores'), findsNothing);
      }
    },
  );

  testWidgets('editar o perfil atualiza o perfil e o início', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await irParaPerfil(tester);
    // Sem redes, o cabeçalho não mostra ícone nenhum.
    expect(find.bySemanticsLabel(RegExp('^Abrir ')), findsNothing);
    await tocar(tester, dica('Editar perfil'));
    await tester.pumpAndSettle();

    await tester.enterText(campo('Nome'), 'Bia Souza');
    await tester.enterText(campo('GitHub'), 'instagram.com/bia');
    await tocar(tester, find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cole o link completo'), findsOneWidget);

    await tester.enterText(campo('GitHub'), 'github.com/bia');
    await tocar(tester, find.text('Salvar'));
    await esperar(tester, find.text('Bia Souza'));
    // A rede aparece só como ícone no cabeçalho, com o nome na dica.
    expect(dica('GitHub'), findsOneWidget);
    expect(find.bySemanticsLabel('Abrir GitHub'), findsOneWidget);
    expect(find.text('github.com/bia'), findsNothing);

    await irParaInicio(tester);
    expect(find.text('Olá, Bia!'), findsOneWidget);
  });

  testWidgets('central LGPD permite exportar dados e excluir conta local', (
    tester,
  ) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));

    await irParaPerfil(tester);
    await tocar(tester, find.text('Privacidade e dados (LGPD)'));
    await esperar(tester, find.text('Resumo dos seus dados neste aparelho'));
    expect(find.textContaining('Registrado em'), findsOneWidget);

    await tocar(tester, find.text('Exportar meus dados (JSON)'));
    await esperar(tester, find.text('Seus dados (JSON)'));
    await tocar(tester, find.text('Fechar'));
    await tester.pumpAndSettle();

    await tocar(tester, find.text('Excluir minha conta e dados'));
    await esperar(tester, find.text('Excluir conta e dados?'));
    await tocar(tester, find.text('Excluir definitivamente'));
    await esperar(tester, find.text('Primeira vez aqui?'));

    // Tentar entrar de novo confirma que a conta foi apagada do aparelho.
    await tester.enterText(campo('E-mail'), 'ana@email.com');
    await tester.enterText(campo('Senha'), 'senha-a1');
    await tocar(tester, find.widgetWithText(FilledButton, 'Entrar'));
    await esperar(tester, find.textContaining('Não há conta com este e-mail'));
  });

  testWidgets('voltar com alterações pede confirmação', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await irParaPerfil(tester);
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();

    await tester.enterText(campo('Nome'), 'Outra');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();

    expect(find.text('Ana Lima'), findsOneWidget);
  });

  testWidgets('abrir o módulo 1 dá o troféu, e só uma vez', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await irParaTrofeus(tester);
    await esperar(tester, find.text('0 de 16 conquistados'));
    await irParaInicio(tester);

    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    final aviso = find.text('Troféu conquistado: Ponto de partida');
    await esperar(tester, aviso);
    await tester.tap(find.text('Ver'));
    await esperar(tester, find.text('1 de 16 conquistados'));
    // Só a bola aparece; a missão e a data vêm ao tocar nela.
    expect(find.textContaining('Conquistado em'), findsNothing);
    await tocar(tester, dica('Ponto de partida'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Conquistado em'), findsOneWidget);
    expect(find.text('Missão'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(aviso, findsNothing);

    await irParaInicio(tester);
    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(aviso, findsNothing);
  });

  testWidgets('o aviso de troféu some sozinho', (tester) async {
    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await tocar(tester, find.text('Módulo 1'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    final aviso = find.text('Troféu conquistado: Ponto de partida');
    await esperar(tester, aviso);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(aviso, findsNothing);
  });

  testWidgets('foto escolhida é cortada, reduzida e salva', (tester) async {
    final (conta, grande) = (await tester.runAsync(() async {
      final gravador = ui.PictureRecorder();
      ui.Canvas(gravador).drawColor(Colors.red, BlendMode.src);
      final imagem = await gravador.endRecording().toImage(1200, 700);
      final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
      return (
        await contas.criar(
          nome: 'Ana',
          email: 'ana@email.com',
          senha: 'senha-a1',
        ),
        png!.buffer.asUint8List(),
      );
    }))!;

    await tester.pumpWidget(
      MaterialApp(
        home: TelaEditarPerfil(
          conta: conta,
          contas: contas,
          escolherFoto: () async => grande,
        ),
      ),
    );
    await tester.tap(find.text('Escolher foto'));
    await esperar(tester, find.text('Remover foto'));
    await tocar(tester, find.text('Salvar'));

    await tester.runAsync(() async {
      Uint8List? foto;
      for (var i = 0; i < 100 && foto == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        foto = (await contas.contaAtual())?.foto;
      }
      final codec = await ui.instantiateImageCodec(foto!);
      final salva = (await codec.getNextFrame()).image;
      expect((salva.width, salva.height), (320, 320));

      await expectLater(
        prepararFoto(Uint8List.fromList([1, 2, 3])),
        throwsA(anything),
      );
    });
  });

  testWidgets('perfil e troféus cabem em celular pequeno', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await criarAna(tester);
    await esperar(tester, find.text('Olá, Ana!'));
    await irParaTrofeus(tester);
    await esperar(tester, find.text('0 de 16 conquistados'));
    await irParaPerfil(tester);
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();
    expect(campo(RedeSocial.site.nome), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'concluir uma lição libera a próxima, exibe síntese e fica salvo',
    (tester) async {
      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      await irParaTrilha(tester);
      await esperar(tester, find.text('Comece aqui'));

      await tocar(tester, find.text('Onde ela acontece'));
      await tester.pumpAndSettle();
      expect(
        find.text('Conclua "O que é atividade física" para abrir esta lição.'),
        findsOneWidget,
      );

      await tocar(tester, find.text('O que é atividade física'));
      await tester.pumpAndSettle();
      expect(find.text('Objetivo desta lição'), findsOneWidget);
      expect(find.text('Corpo em movimento'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      // Na página 2, tentar fechar pede confirmação (prevenção de erros).
      await tester.tap(find.byTooltip('Fechar lição'));
      await tester.pumpAndSettle();
      expect(find.text('Sair da lição?'), findsOneWidget);
      await tester.tap(find.text('Continuar lendo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Para lembrar'), findsOneWidget);
      await tester.tap(find.text('Concluir lição'));

      await esperar(tester, find.text('1 de 5 lições concluídas'));
      expect(find.text('Concluída'), findsOneWidget);
      expect(find.text('Continue aqui'), findsOneWidget);

      await tocar(tester, find.text('Onde ela acontece'));
      await tester.pumpAndSettle();
      expect(find.text('No tempo livre'), findsOneWidget);
      await tester.tap(find.byTooltip('Fechar lição'));
      await tester.pumpAndSettle();
      expect(find.text('1 de 5 lições concluídas'), findsOneWidget);

      await abrir(tester);
      await esperar(tester, find.text('1 de 5 lições concluídas'));
    },
  );

  testWidgets(
    'terminar lições libera quiz com feedback explicativo, troféus e persistência',
    (tester) async {
      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      await irParaTrilha(tester);
      await esperar(tester, find.text('Comece aqui'));

      // Quiz fica bloqueado antes de concluir todas as lições.
      await tocar(tester, find.text('Quiz do módulo').first);
      await esperar(
        tester,
        find.text('Conclua todas as lições do módulo para liberar o quiz.'),
      );

      await concluirTodasLicoesModulo1(tester);
      expect(find.text('Concluída'), findsNWidgets(5));
      expect(find.text('Responder agora'), findsOneWidget);

      await tocar(tester, find.text('Quiz do módulo').first);
      await tester.pumpAndSettle();

      // Primeira tentativa: erra a primeira (4/5 -> aprovado com revisão).
      await responderQuizModulo1(tester, errarPrimeira: true);
      await esperar(tester, find.text('Módulo concluído!'));
      expect(find.text('Você acertou 4 de 5 perguntas.'), findsOneWidget);
      expect(find.text('Vale revisar na trilha'), findsOneWidget);
      expect(find.text('O que é atividade física'), findsOneWidget);

      // Refaz o quiz e gabarita (5/5).
      await tocar(tester, find.text('Refazer quiz'));
      await tester.pumpAndSettle();
      await responderQuizModulo1(tester, errarPrimeira: false);
      await esperar(tester, find.text('Excelente domínio!'));
      expect(find.text('Você acertou 5 de 5 perguntas.'), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // 2 tentativas salvas

      await tocar(tester, find.text('Voltar para a trilha'));
      await esperar(tester, find.text('Aprovado (5/5)'));
      expect(find.text('Quiz 5/5'), findsOneWidget);

      // Volta ao início em 1 toque e vê o Nível 4 atualizado.
      await tester.tap(find.byTooltip('Voltar ao início'));
      await esperar(tester, find.text('Nível 4'));

      // Chegada ao módulo 1, primeiro quiz e módulo 1 concluído, salvos na
      // aba Troféus.
      await irParaTrofeus(tester);
      await esperar(tester, find.text('3 de 16 conquistados'));

      // Reabrir o app abre no Início (não fica preso na trilha) preservando tudo.
      await abrir(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      expect(find.text('Nível 4'), findsOneWidget);
      await irParaTrilha(tester);
      await esperar(tester, find.text('Aprovado (5/5)'));
    },
  );

  testWidgets(
    'início, trilha, lição e quiz cabem em celular pequeno com letra grande',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      await irParaTrilha(tester);
      await esperar(tester, find.text('Comece aqui'));
      await concluirTodasLicoesModulo1(tester);
      await tocar(tester, find.text('Quiz do módulo').first);
      await tester.pumpAndSettle();
      await responderQuizModulo1(tester);
      await esperar(tester, find.text('Excelente domínio!'));
      await tocar(tester, find.text('Voltar para a trilha'));
      await esperar(tester, find.text('Aprovado (5/5)'));
      await irParaInicio(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      expect(tester.takeException(), isNull);
    },
  );

  group('conta criada antes do registro de consentimento (LGPD)', () {
    /// Simula uma conta da versão 4 do banco, que não guardava o consentimento.
    Future<void> criarContaAntiga(WidgetTester tester) async {
      await tester.runAsync(() async {
        await contas.criar(
          nome: 'Ana Lima',
          email: 'ana@email.com',
          senha: 'senha-a1',
        );
        await banco.customStatement(
          'UPDATE usuarios SET consentimento_lgpd_em = NULL, '
          'versao_privacidade = NULL',
        );
      });
    }

    testWidgets('pede o consentimento antes de abrir o app', (tester) async {
      await criarContaAntiga(tester);
      await abrir(tester);
      await esperar(tester, find.text('Antes de continuar'));
      expect(find.byType(NavigationBar), findsNothing);

      await tocar(tester, find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Marque a caixa acima para continuar.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tocar(tester, find.byType(Checkbox));
      await tocar(tester, find.text('Continuar'));
      await esperar(tester, find.text('Olá, Ana!'));

      final conta = await tester.runAsync(contas.contaAtual);
      expect(conta?.consentimentoLgpdEm, isNotNull);

      // Registrado: na próxima abertura vai direto para o início.
      await abrir(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      expect(find.text('Antes de continuar'), findsNothing);
    });

    testWidgets('quem não concorda pode sair sem consentir', (tester) async {
      await criarContaAntiga(tester);
      await abrir(tester);
      await esperar(tester, find.text('Antes de continuar'));

      await tocar(tester, find.text('Sair da conta'));
      await esperar(tester, find.widgetWithText(FilledButton, 'Entrar'));
      final conta = await tester.runAsync(contas.contaAtual);
      expect(conta, isNull);
    });

    testWidgets('tela de consentimento cabe em celular pequeno', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await criarContaAntiga(tester);
      await abrir(tester);
      await esperar(tester, find.text('Antes de continuar'));
      expect(tester.takeException(), isNull);
    });
  });

  group('barra de navegação flutuante', () {
    Rect retanguloDaBarra(WidgetTester tester) =>
        tester.getRect(find.byType(NavigationBar));

    testWidgets('no computador fica estreita, centralizada e solta da borda', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));

      final barra = retanguloDaBarra(tester);
      expect(barra.width, lessThanOrEqualTo(440));
      expect(barra.center.dx, closeTo(640, 1));
      expect(barra.bottom, lessThan(800));
    });

    testWidgets('o fim de cada aba fica acima da barra', (tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await criarAna(tester);
      await esperar(tester, find.text('Olá, Ana!'));
      final topoDaBarra = retanguloDaBarra(tester).top;

      for (final (rotulo, ultimo) in [
        ('Início', find.textContaining('Conteúdo introdutório')),
        ('Trilha', find.textContaining('Conteúdo introdutório')),
        ('Perfil', find.text('Sair da conta')),
      ]) {
        await tester.tap(aba(rotulo));
        await tester.pumpAndSettle();
        await tester.fling(
          find.byType(Scrollable).last,
          const Offset(0, -4000),
          4000,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(ultimo.last).bottom,
          lessThanOrEqualTo(topoDaBarra),
          reason: rotulo,
        );
      }
    });
  });
}
