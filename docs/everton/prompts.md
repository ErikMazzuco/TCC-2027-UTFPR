# Registro de Prompts

Arquivo destinado ao registro dos prompts enviados durante a revisão de orientação do projeto **FitTrilha**, para avaliação e eventual reprodução pelo Erik em seu ambiente.

---

## Prompt 1 — 2026-12-14 09:56

```text
Em docs, crie uma pasta chamada everton
```

**Resultado:** Pasta `docs/everton` criada.

---

## Prompt 2 — 2026-12-14 09:57

```text
Nessa pasta, registre todos os prompts que eu te enviar em um arquivo markdown. O objetivo será eu enviar ao Erik os prompts executados para ele poder avaliar e, caso queira, executar em seu ambiente
```

**Resultado:** Arquivo `docs/everton/prompts.md` criado com o registro dos prompts da sessão.

---

## Prompt 3 — 2026-12-14 09:58

```text
Coloque esse arquivo em uma pasta chamada tcc1, dentro de docs
```

**Anexo:** PDF do TCC 1 (*Desenvolvimento de uma Plataforma Educacional Gamificada para Apoio ao Aprendizado de Conceitos Fitness* — Erik Matheus Mazzuco, versão 7.0).

**Resultado:** Pasta `docs/tcc1` criada e arquivo salvo em `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf`.

---

## Prompt 4 — 2026-12-14 10:00

```text
Preciso que o projeto tenha a possibilidade de ser executado no iphone
```

**Resultado:**
- Estrutura da plataforma iOS gerada via `flutter create --platforms=ios --org br.edu.utfpr .` (`ios/` e atualização de `.metadata` e `analysis_options.yaml`).
- Permissão `NSPhotoLibraryUsageDescription` adicionada em `ios/Runner/Info.plist` para suporte ao `image_picker` na seleção de foto de perfil.
- Build de verificação para simulador iOS (`flutter build ios --simulator --no-codesign`) concluído com sucesso (`build/ios/iphonesimulator/Runner.app`).

---

## Prompt 5 — 2026-12-14 10:05

```text
Eu precisei criar o launch.json para poder executar o aplicativo
```

**Observação:** O arquivo `.vscode/launch.json` foi criado manualmente pelo orientador com as configurações de execução/depuração para Flutter (`lib/main.dart`, além dos modos `profile` e `release`). Como `.vscode/` não está ignorado no `.gitignore`, o arquivo ficou versionado na branch de revisão.

---

## Prompt 6 — 2026-12-14 10:08

```text
Vários problemas existem na guia problems. Investigue o que são, corrija e registre o que identificou e como corrigiu
```

**O que foi identificado:**
- A análise estática (`flutter analyze`) apontou **20 avisos** do tipo `deprecated_member_use`: o import `package:flutter/material.dart` foi marcado como obsoleto após o Flutter `3.47.0-0.0.pre` (no ambiente do orientador com Flutter `3.50.2`), recomendando a migração para `package:material_ui/material_ui.dart`.
- Além disso, `dart fix --dry-run` identificou a necessidade de declarar a dependência `material_ui` em `pubspec.yaml` (`missing_dependency`).

**Como foi corrigido:**
- Executado `dart fix --apply`, realizando **21 correções em 21 arquivos**:
  - Adicionada a dependência `material_ui` em `pubspec.yaml`.
  - Substituído `import 'package:flutter/material.dart';` por `import 'package:material_ui/material_ui.dart';` em 19 arquivos de `lib/` e em `test/widget_test.dart`.
- Executado `flutter pub get` para resolver e atualizar `pubspec.lock`.

**Verificação:** `flutter analyze` (`No issues found!`) e `flutter test` (32/32 testes passando).

---

## Prompt 7 — 2026-12-14 10:11

```text
Investigue qual versão o projeto está criado e caso não seja a última versão, oriente a atualizar
```

**Diagnóstico:**
- **Versão original de criação do projeto:** Flutter `3.47` (revisão `c197ca5199e9ee5661e865596c9c07294dfab51c` registrada em `.metadata` nas plataformas `android`, `web` e `windows`, e documentada no Quadro 3 do TCC 1) e Dart SDK `^3.13.7` (`pubspec.yaml`).
- **Ambiente do orientador:** Flutter `3.50.2` (revisão `7ba05ddf9b`) e Dart `3.14.2` (onde a plataforma `ios` foi gerada).
- **Dependências desatualizadas (`flutter pub outdated`):** `cupertino_icons` (`1.0.9` → `2.0.0`), `drift` (`2.35.4` → `2.36.0`, já em `^2.36.0` no `drift_dev`), `material_ui` (declarada como `any`, resolvida em `1.13.0`) e transitivas (`vector_math`, `cross_file`, `material_color_utilities`, `test_api`).

**Orientações fornecidas:** Passos para atualizar o Flutter (`flutter upgrade`), ajustar restrições em `pubspec.yaml`, regenerar o Drift (`build_runner`) e alinhar a versão do SDK entre orientador e estudante antes de elevar `environment.sdk`.

---

## Prompt 8 — 2026-12-14 10:28

```text
Caso  não haja o arquivo CLAUDE.md e AGENTS.md, crie eles e os ajuste para que tenhamos eles nos auxiliando durante o processo de desenvolvimento
```

**Resultado:**
- Verificado que `AGENTS.md` e `CLAUDE.md` não existiam na raiz do repositório.
- Criados [AGENTS.md](../../AGENTS.md) e [CLAUDE.md](../../CLAUDE.md) com a arquitetura em camadas (`interface/`, `dominio/`, `dados/`), princípios pedagógicos e de gamificação do TCC, regras do Drift/SQLite offline, convenções em português, cuidados multiplataforma e comandos de verificação (`flutter analyze`, `flutter test`, `build_runner`).

---

## Prompt 9 — 2026-12-14 10:35

```text
Registre que tudo que você fizer, deverá ser feito sempre como Sênior, independente se for para UI/UX ou implementação de código. Além disso, precisa ter o mesmo perfil didático/pedagógico para a etapa de gamificação focado na área do projeto, que pode ser visto sempre que precisar em docs/tcc1/tcc1-erik-matheus-mazzuco.pdf
```

**Resultado:**
- Diretrizes de **atuação em nível Sênior** (para código e UI/UX) e **perfil didático/pedagógico** na gamificação (com referência permanente a `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf`) registradas em [AGENTS.md](../../AGENTS.md) e [CLAUDE.md](../../CLAUDE.md).

---

## Prompt 10 — 2026-12-14 10:36

```text
Agora, aplique todo esse conhecimento no que projeto já implementado pelo erik que temos no workspace
```

**Escopo escolhido:** Aprimoramento completo (Engenharia Sênior + UI/UX segundo Heurísticas de Nielsen/ISO 9241-11 + Gamificação Pedagógica do Módulo 1 alinhada ao TCC 1).

**Resumo do que foi aplicado:**
1. **Engenharia Sênior, Performance e Persistência (SQLite + Drift v4):**
   - `lib/main.dart`: inicialização explícita com `WidgetsFlutterBinding.ensureInitialized()`.
   - `lib/dados/protetor_senha.dart`: execução do Argon2id em isolate separado via `compute` em plataformas nativas (Android, iOS, macOS, Windows), evitando travamento de animações no login/cadastro.
   - `lib/dados/contas_repositorio.dart`: eliminação de condição de corrida (TOCTOU) na checagem de e-mail duplicado dentro da transação de criação e guarda contra conta inexistente em `atualizarPerfil`.
   - `lib/dados/banco/banco.dart` e `lib/dados/progresso_repositorio.dart`: evolução do schema para **versão 4** com tabela `ResultadosQuiz` (chave composta `usuarioId + quiz` que impede duplicação em reexecuções, preservando `melhorAcertos`, `tentativas` e `aprovado`), com migração compatível desde v1/v2/v3 e código regenerado via `build_runner`.
   - `lib/interface/perfil/foto.dart`: liberação segura de recursos gráficos em `try/finally`.
   - `lib/interface/inicio/cartao_modulo.dart`, `caminho_licoes.dart` e `tela_inicio.dart`: proteção contra divisão por zero, guarda de índice (`i > 0`), `listEquals` no `shouldRepaint` do `CustomPainter`, recarga em `didUpdateWidget` ao trocar conta e indicador de carregamento inicial.
2. **Gamificação Pedagógica (TCC 1 — Anderson & Krathwohl, Roediger & Karpicke, Hattie & Timperley, Ryan & Deci, Bai et al., Zuckerman & Gal-Oz):**
   - `lib/dominio/quiz.dart`, `lib/dominio/modulo.dart`, `lib/dominio/progresso.dart`, `lib/dominio/conquista.dart`: modelagem de `QuizModulo`, `PerguntaQuiz` (com feedback específico por alternativa e vinculação à lição para revisão), `ResultadoQuiz`, `NivelAprendizagem` e `ResumoProgresso` 100% individuais (sem rankings punitivos).
   - `lib/dados/trilha_inicial.dart`: adição de **objetivo de aprendizagem** e síntese **"Para lembrar"** em todas as 5 lições do Módulo 1, criação do **Quiz do Módulo 1** (5 perguntas baseadas no *Guia de Atividade Física para a População Brasileira*, Ministério da Saúde, 2021, pp. 7–9, critério mínimo 4/5) e constante de **aviso educativo** do TCC.
   - `lib/interface/quiz/tela_quiz.dart`: nova tela de quiz com confirmação intencional em 2 passos, **feedback explicativo curto imediato** (em acertos e erros, em tom construtivo), persistência imediata ao finalizar, tela de resultado com recomendação das lições para revisar e opção de refazer sem duplicar registros.
   - Desbloqueio real e persistente de todos os 4 troféus (`Ponto de partida`, `Primeira resposta`, `Na ponta da língua` e `Base formada`).
3. **UI/UX Sênior, Heurísticas de Nielsen, Acessibilidade e iOS:**
   - `lib/interface/inicio/painel_progresso.dart`: painel individual de nível, pontos de aprendizagem com significado real e atalho para troféus.
   - `lib/interface/licao/tela_licao.dart`: contador visível de páginas (`1/3`), cartão de objetivo na 1ª página, cartão *"Para lembrar"* na última página e diálogo de confirmação ao fechar no meio da leitura (Heurísticas #1 e #5).
   - `lib/interface/inicio/detalhes_modulo.dart`: exibição do status real de cada lição, critério do quiz e aviso educativo do TCC.
   - `lib/interface/formulario.dart`, `tela_login.dart`, `tela_criar_conta.dart`, `tela_editar_perfil.dart`, `estrutura_acesso.dart`: validação reativa após a 1ª tentativa com erro (Heurística #9), ícone de erro para acessibilidade sem depender só de cor, margem inferior segura para o Home Indicator do iPhone e fechamento do teclado ao rolar.
   - `lib/interface/perfil/tela_perfil.dart` e `aba_trofeus.dart`: resumo individual de progresso, recuperação de erro ao carregar troféus (*"Tentar de novo"*), barra de progresso de troféus, aviso educativo e confirmação antes de sair da conta (Heurística #5).
4. **Verificação:** `flutter analyze` (`No issues found!`), `flutter test` (35/35 testes passando) e `flutter build ios --simulator --no-codesign` com sucesso.

---

## Prompt 11 — 2026-12-14 10:53

```text
Eu reiniciei e estou preso nessa tela
```

**Anexo:** Captura de tela do iPhone 17 Pro Max Simulator mostrando a trilha rolada até o final do Módulo 1 (`Quiz do módulo — Responder agora`, com as lições anteriores concluídas e o Módulo 2 bloqueado abaixo).

**Diagnóstico inicial:** Identificado que o app não havia congelado e sim entrado diretamente na trilha rolada sem saída óbvia; esclarecimento solicitado ao usuário e resolvido integralmente no Prompt 13.

---

## Prompt 12 — 2026-12-14 10:54

```text
O aplicativo parece não ter ícone, launch screen e splashscreen. Verifique se tem onboarding e esteja regularizado com a LGPD
```

**Diagnóstico inicial:**
- Ícones e telas de abertura ainda usavam o template padrão do Flutter (`plataforma_fitness`, fundo branco e ícone azul do Flutter).
- Não havia **Splash Screen** (apenas tela verde vazia durante o carregamento), nem **Onboarding** inicial.
- Embora o app já protegesse senhas com hash/sal e removesse metadados EXIF da foto localmente, faltavam mecanismos formais da **LGPD (Lei nº 13.709/2018)**: Aviso de Privacidade acessível, consentimento livre/informado/registrado no cadastro, transparência de dados armazenados, exportação (portabilidade) e eliminação definitiva da conta e dados.

**O que foi implementado:**
1. **Ícone oficial do FitTrilha em todas as plataformas:**
   - Criado o emblema próprio do FitTrilha (verde `#0B6E4F` → `#084F39`, haltere minimalista + trilha ascendente + nó dourado `#F2B632`), salvo em `assets/icon/fittrilha_icon.png` (declarado em `pubspec.yaml`) e gerado para todos os tamanhos em **iOS** (19 ícones + `CFBundleDisplayName` = `FitTrilha`), **Android** (`mipmap-*/ic_launcher.png` + `android:label="FitTrilha"`), **Web** (`favicon.png`, `web/icons/`, `manifest.json`, `index.html`) e **Windows** (`app_icon.ico`).
2. **Launch Screen nativa + Splash Screen em Flutter:**
   - **iOS:** `LaunchScreen.storyboard` com fundo `#0B6E4F` e `LaunchImage.imageset` (`1x`, `2x`, `3x`) centralizados.
   - **Android:** `values/colors.xml`, `drawable/launch_background.xml` e `drawable-v21/launch_background.xml` com fundo `#0B6E4F` e `mipmap/launch_image` centralizado.
   - **Flutter:** `lib/interface/marca_app.dart` (`EmblemaApp`, aplicado também em Login/Cadastro) e `lib/interface/splash/tela_splash.dart` integrada em `lib/app.dart` e `lib/main.dart`, garantindo transição contínua sem flash branco.
3. **Onboarding pedagógico (`lib/interface/onboarding/tela_onboarding.dart`):**
   - 3 etapas (aprendizado conceitual baseado em fontes oficiais, gamificação sem competição punitiva + aviso educativo, armazenamento 100% offline e LGPD) com botões *Pular*, *Voltar*, *Próximo*, *Começar* e atalho para o Aviso de Privacidade.
   - Persistido na tabela `ConfiguracoesApp` (Drift schema **v5**): exibido apenas no primeiro acesso e acessível novamente em *Login → Conhecer o app* ou *Perfil → Rever apresentação*.
4. **Regularização completa com a LGPD (`lib/dominio/privacidade.dart`, `lib/interface/privacidade/tela_privacidade.dart`, `lib/dados/banco/banco.dart`, `lib/dados/contas_repositorio.dart`):**
   - **Aviso de Privacidade** claro (finalidade acadêmica UTFPR, dados coletados, armazenamento 100% offline, base legal e direitos do Art. 18), acessível no Onboarding, Login, Cadastro e Perfil.
   - **Consentimento expresso e registrável (Art. 7º, I e Art. 8º, § 2º):** checkbox obrigatório (desmarcado por padrão) em `TelaCriarConta`, gravando `consentimentoLgpdEm` e `versaoPrivacidade` em `Usuarios` (com opção de registro para contas migradas de versões anteriores).
   - **Central de Privacidade e Direitos (Art. 18):** acessível em *Perfil → Privacidade e dados (LGPD)* com resumo dos dados armazenados, **exportação em JSON** (sem hash/sal de senha, com cópia para área de transferência) e **exclusão definitiva da conta e todos os dados locais** em cascata (`ON DELETE CASCADE`).
5. **Verificação:** `flutter analyze` (`No issues found!`), `flutter test` (40/40 testes passando) e `flutter build ios --simulator --no-codesign` com sucesso.

---

## Prompt 13 — 2026-12-14 11:03

```text
1. Ela não travou. Apenas não consigo sair dela. Para onde ir se não quero continuar a trilha?
2. Tudo acessível. Veja a figura de conclusão do quizz
3. O que preciso é uma maneira de sair da trilha e voltar para a página ou inicial, ou anterior a ela
```

**Diagnóstico de UX (Heurísticas #3 Controle e liberdade do usuário e #6 Reconhecimento em vez de memorização; Seção 3.2.4 do TCC):**
- A trilha era a própria tela raiz do aplicativo e rolava automaticamente para o final, sem barra de navegação nem página inicial (Dashboard) separada — gerando a sensação de ficar "preso" na trilha.

**O que foi implementado:**
- **Separação entre Página Inicial (Dashboard) e Trilha (`lib/interface/inicio/aba_dashboard.dart`, `lib/interface/inicio/aba_trilha.dart`, `lib/interface/inicio/tela_inicio.dart`):**
  - Ao abrir ou reiniciar o app logado, a pessoa chega à página **Início** (Dashboard), com saudação, `PainelProgresso`, cartão *"Próximo passo"* (para continuar a lição/quiz ou abrir a trilha completa) e visão geral dos módulos.
- **Barra de navegação principal (`NavigationBar` em `lib/interface/inicio/tela_inicio.dart` e tema em `lib/interface/tema.dart`):**
  - 4 destinos fixos e sempre visíveis (alinhados à Seção 3.2.4 do TCC): **Início**, **Trilha**, **Troféus** e **Perfil**.
- **Saída explícita da Trilha:**
  - Além da barra inferior (1 toque para **Início**, **Troféus** ou **Perfil**), a `AppBar` da aba **Trilha** possui botão **Voltar ao início** (`Icons.arrow_back`) à esquerda e **Ir para o topo** (`Icons.vertical_align_top`) à direita; o botão voltar do sistema também retorna ao **Início** em vez de fechar o app.
- **Perfil integrado (`lib/interface/perfil/tela_perfil.dart`):**
  - Extraído `CorpoPerfil` reutilizável diretamente na aba **Perfil** (sem `Scaffold` aninhado), com atalho para **Troféus**, **Editar perfil**, **Privacidade e dados (LGPD)**, **Rever apresentação** e **Sair da conta**.

**Verificação:** `flutter analyze` (`No issues found!`) e `flutter test` (40/40 testes passando).

---

## Prompt 14 — 2026-12-14 11:16

```text
Excelente. Agora, preciso que você crie uma branch para tudo que fizemos, faça commit e push. Depois, preciso que analise nosso arquivo de prompts analise todo o conteúdo dele e gere um documento para eu encaminhar ao Erik, que teste o que fizemos na nova branch e que possa, caso queira, seguir tudo que fizemos na branch dele. Importante, registre que cada funcionalidade, ajuste, correção, mudança, tenha uma issue e que um changelog seja registrado para facilitar minha leitura e acompanhamento como orientador. Que o Erik me envie atualizações uma vez por semana
```

**Resultado:**
- Branch `everton/revisao-orientacao-tcc` criada a partir de `main`.
- Regras de governança (1 Issue por funcionalidade/ajuste/correção/mudança, manutenção do `CHANGELOG.md` e envio de atualizações semanais ao orientador) registradas em [AGENTS.md](../../AGENTS.md), [CLAUDE.md](../../CLAUDE.md), [CHANGELOG.md](../../CHANGELOG.md) e no documento de orientações [orientacoes-para-erik.md](orientacoes-para-erik.md).
- Commit e push realizados na branch `everton/revisao-orientacao-tcc`.

---

## Prompt 15 — 2026-12-14 11:22

```text
Gere uma versão PDF das orientações
```

**Resultado:**
- Gerado o PDF diagramado em `docs/everton/orientacoes-para-erik.pdf` (5 páginas A4 com cabeçalho institucional UTFPR/FitTrilha, emblema oficial, blocos de código, callouts e tabela de rastreabilidade) a partir de `docs/everton/orientacoes-para-erik.md`, validado visualmente e publicado na branch `everton/revisao-orientacao-tcc`.
