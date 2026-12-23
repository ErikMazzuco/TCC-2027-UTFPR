# Changelog — FitTrilha

Todas as mudanças relevantes deste projeto devem ser registradas neste arquivo para facilitar o acompanhamento contínuo pelo orientador (Prof. Dr. Everton Coimbra de Araujo) e a rastreabilidade exigida no TCC.

O formato segue o padrão [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). **Cada item deve referenciar a Issue correspondente no GitHub** (ex.: `#12`).

---

## [Não publicado]

### Adicionado

- **Páginas públicas no site (#62):**
  - [Sobre o FitTrilha](https://erikmazzuco.github.io/TCC-2027-UTFPR/sobre.html): o que é o app, os módulos da trilha, por que ele pede dados e quem faz.
  - [Aviso de Privacidade](https://erikmazzuco.github.io/TCC-2027-UTFPR/privacidade.html) completo, com o mesmo texto e a mesma versão do app. Dá para ler antes de criar a conta.
  - As duas abrem sem JavaScript e, no app instalado, sem internet. Cada publicação as gera a partir do código do app, então elas não ficam diferentes dele.
  - Código que prova ao Google que o site é do projeto.

### Alterado

- O guia da entrada com o Google explica que publicar vale na hora e que a verificação da marca é opcional, com o passo a passo para tentar (#61, #62).

---

## [0.8.0] — 2026-12-23

Instala por cima da v0.7.0, sem desinstalar nem perder os dados.

### Adicionado

- **Entrar com o Google (#61):**
  - Botão "Continuar com o Google" no login. O app abre a página do Google e volta sozinho, no site, no app instalado e no Android. O botão só aparece com a opção ligada no Supabase e com internet.
  - Quem já tinha conta com o mesmo e-mail continua nela, com o progresso. A senha de antes segue valendo.
  - Conta criada pelo Google não tem senha no aparelho. Se a pessoa tentar entrar com senha, o app explica o caminho certo.
  - Desistir na página do Google volta ao login com uma explicação.
  - Passo a passo da configuração em `supabase/configurar_google.md`.
- **Módulo 4, "Segurança no exercício", que completa a trilha (#60):**
  - Quatro lições: começar e terminar devagar; técnica, respiração e esforço; equipamento, lugar e calor; e sinais para parar.
  - Quiz de 5 perguntas, com explicação em cada resposta. O módulo abre com a aprovação no quiz do módulo 3.
  - Fontes: Guia de Atividade Física para a População Brasileira (2021), MedlinePlus (2025 e 2026), Biblioteca Virtual em Saúde (2013) e Ministério da Saúde (2026).
- **Desafio "Semáforo da segurança" no módulo 4 (#60):**
  - A pessoa lê uma situação e acende a luz certa: "Pare e busque ajuda", "Ajuste antes de seguir" ou "Pode seguir". São três fases (na rua, na academia e no jogo com os amigos), com 4 situações sorteadas em cada uma.
  - Ao errar, o app diz para que serve a luz escolhida e dá uma dica, sem entregar a resposta. Sem cronômetro nem vidas.
  - Cada luz tem cor, ícone e texto, para não depender só da cor. Funciona com teclado, leitor de tela e letra grande.
  - O último troféu secreto da fileira de jogos foi revelado: "Sinal verde".
- Dois níveis novos: "Recuperação em dia" e "Movimento seguro". Antes, o nível parava de subir no módulo 2 (#60).

### Alterado

- **Aviso de Privacidade 2.3 (#61):** explica o que o Google informa ao app. Como o texto mudou, todos confirmam de novo ao abrir.
- O perfil e o progresso só vão para a conta online depois do aceite do Aviso de Privacidade (#61).
- No módulo 3, a orientação sobre dor no peito agora diz quando é urgência e manda ligar 192, o SAMU. Antes, indicava só a Unidade Básica de Saúde (#60).
- Com tudo concluído, o Início mostra "Trilha completa!" e convida a revisar as lições, refazer os quizzes e jogar os desafios (#60).
- Os quatro desafios usam a mesma estrutura de tela, o que evita código repetido. Ao trocar de fase, a tela volta ao topo (#60).
- README atualizado: situação do projeto, conta online e fontes de cada módulo (#60).
- O teste do APK no emulador também confere a ida ao Google e a volta ao app, e aceita um APK de teste, sem precisar publicar uma versão (#61).

---

## [0.7.0] — 2026-12-23

Instala por cima da v0.6.0, sem desinstalar nem perder os dados.

### Adicionado

- **"Esqueci minha senha" (#47):**
  - A pessoa informa o e-mail, digita o código que recebeu e cria uma senha nova, que passa a valer na conta online e na entrada sem internet daquele aparelho.
  - O código é digitado no app, em vez de um link, que abriria no navegador, fora do app instalado.
  - O app não diz se o e-mail tem conta, para não revelar a estranhos quem o usa.
- **Confirmação do e-mail ao criar a conta (#47):**
  - Com a opção ligada no Supabase, a conta só é criada no aparelho depois do código certo. Quem fecha o app antes disso continua pelo login.
  - Contas que já existem continuam entrando sem confirmar nada.
  - O painel do administrador deixa de fora os cadastros não confirmados.
- Modelos das mensagens e passo a passo da configuração do envio, em `supabase/` (#47).
- **Desafio "Mapa do corpo" no módulo 2 (#57):**
  - A pessoa toca, num boneco de frente e de costas, no músculo que o jogo pede. São três fases (onde fica, o que faz e no dia a dia), com 4 perguntas sorteadas em cada uma.
  - Ao errar, o app diz qual músculo foi tocado e o que ele faz. A partir do segundo erro na mesma pergunta, mostra uma dica do lugar. Sem cronômetro nem vidas.
  - O conteúdo vem das lições do módulo 2 (Betts et al., OpenStax). O boneco é um esquema didático desenhado no próprio app, nos temas claro e escuro.
  - "Responder pela lista" troca o boneco por uma lista de lugares do corpo, para teclado e leitor de tela.
  - Libera com as lições, não bloqueia o quiz e vale 20 pontos na primeira conclusão. O primeiro troféu secreto da fileira de jogos foi revelado: "Corpo mapeado".
- **Módulo 3, "Descanso e recuperação" (#59):**
  - Quatro lições: por que o músculo cansa, o que é recuperação muscular, a dor comum e a que pede ajuda, e sono e água.
  - Quiz de 5 perguntas, com explicação em cada resposta. O módulo abre com a aprovação no quiz do módulo 2.
  - Fontes: Betts et al. (OpenStax, 2022), Guia de Atividade Física para a População Brasileira (2021) e National Heart, Lung, and Blood Institute (NIH, 2022).
- **Desafio "Jogo da memória" no módulo 3 (#59):**
  - Cada par junta um conceito e a sua descrição. São três fases, com 3, 4 e 5 pares.
  - Sem cronômetro nem vidas: as cartas que não combinam ficam abertas até a pessoa tocar de novo. Só indica revisão quem erra com cartas que já conhecia.
  - Outro troféu secreto da fileira de jogos foi revelado: "Memória afiada".
- **Módulo 4 no fim da trilha (#58, #59):** cartão bloqueado com "Lança em breve". O título é provisório até o tema e a fonte serem definidos com o orientador.

### Alterado

- Aviso de Privacidade na versão 2.2: explica os códigos por e-mail e o envio pelo Gmail. Todos consentem de novo na próxima entrada (#47).
- Os desafios ganharam uma base comum (`Desafio`), com o troféu de cada jogo definido no conteúdo da trilha (#57).
- O painel do administrador mostra quantos desafios o aluno fez ("Desafios 1/3") (#57).
- Configuração do VS Code só com as três formas de rodar o app: normal, profile e release (#11).

### Corrigido

- Três explicações do quiz do módulo 1 iam além do Guia de Atividade Física; a da flexibilidade falava em "amplitude dos movimentos". Agora seguem o texto das páginas citadas. As dos módulos 2 e 3 também foram conferidas com as fontes (#12).

### Documentação

- Definição pedagógica de desafio, com regras de projeto e fundamentos, em `docs/especificacao/desafios.md` (#25).
- Consulta que confere as regras de acesso do banco online, em `supabase/conferencia.sql` (#43).

---

## [0.6.0] — 2026-12-17

Instala por cima da v0.5.1, sem desinstalar nem perder os dados.

### Adicionado

- **Tema escuro (#56):**
  - Por padrão, o app segue o tema claro ou escuro do aparelho. No Perfil, a opção "Tema" escolhe entre Automático, Claro e Escuro, salva no aparelho (banco na versão 7, com migração).
  - As cores viraram uma paleta com versão clara e escura (`ThemeExtension`), lida pelo tema em vez de constantes fixas, e o app troca de tema sem reiniciar.
  - No escuro, o verde de destaque e o dourado dos troféus ficam mais claros para manter o contraste do texto (4,5:1 ou mais, conferido por teste). Os preenchimentos da marca (cabeçalhos, botões, cartões dos módulos) seguem no mesmo verde nos dois temas.
  - Testes da escolha salva, da migração da versão 6, do contraste e da troca pelo Perfil.

---

## [0.5.1] — 2026-12-17

Instala por cima da v0.5.0, sem desinstalar nem perder os dados. Só o APK muda; o site e o iPhone continuam iguais.

### Corrigido

- **Ícone e abertura no Android (#55):**
  - O ícone virou um ícone adaptável: fundo no degradê verde e o desenho dentro da área segura. O Android recorta no formato do aparelho (redondo, cantos arredondados), como os outros apps, em vez de encolher o quadrado num fundo branco.
  - Ícone monocromático para o tema de ícones do Android 13 ou mais novo.
  - A abertura do sistema no Android 12 ou mais novo ficou verde (`#0B6E4F`) com o desenho do ícone, emendando com a tela de abertura do app, sem a tela branca. Vale no modo claro e no escuro.
  - O teste de instalação no emulador agora guarda capturas da abertura, do app aberto e do ícone na grade de apps.

---

## [0.5.0] — 2026-12-17

Instala por cima da v0.4.0 e da v0.4.1, sem desinstalar nem perder os dados.

### Adicionado
- Módulo 2, "Grupos musculares": quatro lições (três tipos de músculo, como os músculos movem o corpo, músculos do tronco, braços e pernas) e um quiz de cinco perguntas com explicação em cada resposta, adaptados de Betts et al., *Anatomy and Physiology 2e* (OpenStax, 2022), com a seção da fonte em cada lição e pergunta. O conteúdo ainda precisa ser validado pelo orientador (#21, #22, #23).
- O módulo 2 abre com a aprovação no quiz do módulo 1: antes disso, a placa, os detalhes e a trilha mostram o que falta. Depois, o "Próximo passo" do Início e a trilha passam para o módulo 2 (#24).
- Níveis 5 ("Corpo em foco", 230 pts) e 6 ("Movimento consciente", 300 pts), para os pontos do módulo 2 (#22).

### Alterado
- Troféus em fileiras de quatro, uma por tipo: chegada aos módulos, quizzes respondidos, módulos concluídos e jogos (com três troféus secretos para os próximos jogos). Cada troféu é só a bola com o ícone, dourada quando ganho; ao tocar, aparecem a missão e a data. "Na ponta da língua" saiu da grade, mas continua salvo para quem ganhou (#54).
- Início mais claro: o nível foi para o topo, ao lado da foto do perfil, e ao toque mostra os detalhes (pontos, quanto falta, lições, quiz e troféus); o bloco grande de nível saiu (#52).
- O cartão "Próximo passo" ficou com uma ação só, e os módulos ganharam a seção "Sua trilha", separada por uma linha, com explicação curta e atalho "Ver trilha" (#52).
- Perfil mais limpo: as redes sociais aparecem só como ícones no cabeçalho, abaixo do e-mail, e a lista com nomes e links saiu; o nome de cada rede fica na dica e no leitor de tela (#51).
- O cartão de nível no Perfil ficou mais compacto, sem o título "Seu progresso", e os troféus viraram um botão com ícone e contagem (#51).

### Corrigido
- No iPhone, pelo navegador ou pelo app na Tela de Início, voltar arrastando da borda não mostra mais a tela toda verde: o app deixou de criar entradas no histórico do navegador só no iOS, e o gesto fica com o próprio app, que volta uma tela. Nos outros sistemas, o botão "voltar" do navegador continua voltando uma tela (#50).

### Corrigido
- A última tela da apresentação não diz mais que os dados ficam só no aparelho "sem envio a servidores": com a conta online, ela explica que há uma cópia num servidor no Brasil, como no Aviso de Privacidade 2.1 (#53).

---

## [0.4.1] — 2026-12-16

Instala por cima da v0.4.0, sem desinstalar nem perder os dados.

### Adicionado
- Workflow "Testar instalação do APK": instala o APK de uma release num emulador Android, confere a atualização por cima com a mesma chave e se o app abre; opcionalmente mostra o que acontece ao atualizar de uma versão anterior (#27, #49).

### Corrigido
- A barra de navegação ficou mais translúcida, com a mesma aparência em todas as abas, e não só no Início (#50).
- No Perfil, puxar além do topo mostra o verde do cabeçalho, sem a faixa clara entre a barra e o cabeçalho (#50).
- No Android, a troca de telas não usa mais a "foto" da tela durante a animação, causa provável da tela toda verde ao voltar com o gesto num Galaxy A03 Core (#50).

---

## [0.4.0] — 2026-12-16

> [!IMPORTANT]
> A partir desta versão o APK é assinado com a chave própria do projeto. Quem instalou a v0.3.0 precisa desinstalá-la uma única vez antes de instalar esta; as próximas versões atualizam por cima, sem perder os dados.

### Adicionado
- APK assinado com chave própria e fixa, guardada só nos segredos do GitHub: as próximas versões instalam por cima da anterior. A publicação confere o certificado e falha se a release sair com a chave de depuração (#49).
- Desafio "Ligue os pares" no módulo 1, entre as lições e o quiz: quatro fases (domínios, intensidade, capacidades físicas e conceitos-chave) com itens sorteados a cada partida. O par errado mostra o que o conceito escolhido significa, sem entregar a resposta; no fim, a tela indica as lições a revisar. Sem cronômetro nem vidas. Vale 20 pontos na primeira conclusão e o troféu "Conexões certas"; dá para jogar de novo para praticar. Fica salvo como etapa concluída, sincroniza com a conta online e aparece no painel do administrador (#25).
- Painel do administrador no próprio app (Perfil → Painel do administrador), só para contas marcadas como admin no Supabase: resumo da turma, lista de alunos em ordem alfabética (sem ranking) com nível, pontos, lições, quiz e troféus, busca e detalhe de cada aluno. Quem libera os dados é a função `painel_alunos()` no banco online, que recusa quem não é admin e não entrega senha, foto nem redes (#48).
- Conta online com Supabase Auth: criar conta exige internet; entrar valida online e, sem internet, entra em conta já usada no aparelho. Contas antigas passam para a conta online no primeiro login com internet (#44).
- Sincronização do perfil, das redes, das lições, dos quizzes e dos troféus com o Supabase ao entrar, ao abrir o app, ao voltar para ele e depois de cada mudança. O progresso nunca regride ao juntar aparelhos, e no perfil vale a edição mais recente. O perfil mostra se a conta está sincronizada (#45).
- Esquema do banco online versionado em `supabase/migrations/`: tabelas com RLS, junção de dados no servidor, armazenamento privado da foto e função de excluir a própria conta (#43).
- Endereço e chave do Supabase lidos de um `.env` fora do Git (modelo em `.env.exemplo`); na publicação, dos segredos do repositório (#43).

### Alterado
- Depois das lições, o próximo passo sugerido é o desafio e, depois dele, o quiz. Na trilha, o anel amarelo fica só na primeira etapa ainda por fazer (#25).
- A exportação de dados (LGPD) chama de "etapasConcluidas" a lista de lições e desafios concluídos (#25).
- Aviso de Privacidade 2.1: nova seção sobre o acompanhamento pelo responsável pelo TCC no painel. Todas as contas consentem de novo (#48).
- Aviso de Privacidade 2.0: explica a cópia online no Supabase. Todas as contas consentem de novo. Excluir a conta apaga também os dados e a foto no servidor, e a exportação indica se a conta é online (#46).
- Banco do aparelho na versão 6, com o vínculo à conta online e o controle do envio do perfil (#45).
- Permissão de internet no Android, para a conta online funcionar no APK (#44).

---

## [0.3.0] — 2026-12-15

### Adicionado
- O app instalado (Tela de Início no iPhone ou botão de instalar no navegador) abre sem internet depois do primeiro acesso. Um service worker próprio guarda cada versão inteira e, com internet, a versão nova aparece ao abrir (#40).
- Instalador de Android (APK) gerado pelo GitHub a cada tag de versão e publicado nas Releases com as notas do CHANGELOG (#41).
- Publicação automática do app no GitHub Pages a cada envio para a `main`, em https://erikmazzuco.github.io/TCC-2027-UTFPR/. Só os arquivos do app ficam online; contas e progresso continuam no navegador de cada pessoa (#38).
- Tela que pede o consentimento do Aviso de Privacidade (LGPD) a contas sem registro, como as criadas antes da versão 5 do banco ou quando o aviso muda de versão. Sem consentir, a pessoa só pode sair ou excluir a conta (#9).

### Alterado
- Ferramentas de build do Android atualizadas para as do Flutter 3.50.3 (Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20); com as versões antigas, o APK não era gerado (#41).
- Flutter atualizado de 3.47.9 para 3.50.3 (Dart 3.14.3), no ambiente local e na publicação automática; `material_ui` fixado em `^1.14.0` em vez de `any` (#10).
- Barra de navegação flutuante: solta das bordas, com cantos arredondados, fundo translúcido com desfoque e largura máxima, para os ícones ficarem próximos no computador. O fim de cada aba ganhou espaço para não ficar atrás da barra (#37).

### Corrigido
- No iPhone, o campo de senha deixava de abrir o teclado depois de tocar no olho (mostrar ou esconder a senha). Era um erro do Flutter para navegador (flutter/flutter#193267), corrigido a partir da versão 3.50.0 (#39).
- Texto "Próximo passo" repetido no cartão do Início: o cartão agora mostra só a ação, como "Responder o quiz do módulo 1" (#8).

---

## [0.2.0] — Revisão do orientador, branch `everton/revisao-orientacao-tcc` (#7)

### Adicionado
- **Suporte à plataforma iOS:** geração da estrutura `ios/` (`br.edu.utfpr.plataformaFitness`) e permissão `NSPhotoLibraryUsageDescription` em `ios/Runner/Info.plist` para seleção de foto de perfil.
- **Identidade visual e telas de abertura:** ícone oficial do **FitTrilha** em todas as plataformas (iOS, Android, Web e Windows), Launch Screen nativa (`#0B6E4F`) para iOS e Android, e Splash Screen animada em Flutter (`TelaSplash`).
- **Onboarding pedagógico:** fluxo inicial de 3 etapas (`TelaOnboarding`) persistido em SQLite (`ConfiguracoesApp`, schema v5), com apresentação da proposta educacional, gamificação individual sem rankings competitivos e transparência LGPD.
- **Regularização com a LGPD (Lei nº 13.709/2018):**
  - Aviso de Privacidade em linguagem clara (`lib/dominio/privacidade.dart` e `TelaPrivacidade`).
  - Consentimento expresso e registrável no cadastro (`consentimentoLgpdEm` e `versaoPrivacidade` em `Usuarios`, schema v5).
  - Central de Privacidade e Direitos no Perfil com resumo dos dados armazenados, exportação estruturada em JSON (sem credenciais sensíveis) e exclusão definitiva da conta e dados locais em cascata (`ON DELETE CASCADE`).
- **Gamificação pedagógica do Módulo 1 (TCC 1):**
  - Objetivos de aprendizagem e síntese *"Para lembrar"* em todas as 5 lições do Módulo 1.
  - **Quiz do Módulo 1** (`TelaQuiz` e `lib/dominio/quiz.dart`) com 5 perguntas baseadas no *Guia de Atividade Física para a População Brasileira* (critério mínimo 4/5), confirmação em 2 passos, feedback explicativo imediato em acertos e erros e indicação das lições para revisão.
  - Persistência consolidada de quizzes na tabela `ResultadosQuiz` (schema v4, sem duplicação em reexecuções, preservando melhor marca, tentativas e aprovação).
  - Painel de progresso individual (`PainelProgresso`) com níveis pedagógicos (`NivelAprendizagem`) e desbloqueio real de todos os 4 troféus (`Ponto de partida`, `Primeira resposta`, `Na ponta da língua` e `Base formada`).
  - Aviso educativo obrigatório do TCC (caráter introdutório, não substitui profissionais habilitados).
- **Nova arquitetura de navegação principal (`NavigationBar`):** separação entre **Início** (Dashboard), **Trilha**, **Troféus** e **Perfil**, com botão **Voltar ao início** e **Ir para o topo** na Trilha.
- **Documentação e governança para agentes e orientação:** `AGENTS.md`, `CLAUDE.md`, `CHANGELOG.md`, `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf`, `docs/everton/prompts.md` e `docs/everton/orientacoes-para-erik.md`.
- **Configuração de execução:** `.vscode/launch.json` para execução/depuração direta no editor.

### Alterado
- Migração dos imports de `package:flutter/material.dart` para `package:material_ui/material_ui.dart` (compatibilidade com Flutter 3.50.2 / eliminação de 20 avisos `deprecated_member_use`).
- Execução do hash Argon2id em isolate separado (`compute`) em plataformas nativas (`lib/dados/protetor_senha.dart`) para manter animações fluidas durante login e cadastro.
- Reforço das Heurísticas de Nielsen em formulários e telas: validação reativa após a 1ª tentativa falha, confirmação ao sair da conta ou fechar lição/quiz em andamento, recuperação de erro na aba de troféus, margem inferior segura no iPhone e responsividade validada em 320×480 com fonte 1,3×.

### Corrigido
- Eliminação de condição de corrida (TOCTOU) na verificação de e-mail duplicado em `ContasRepositorio.criar` e proteção contra conta inexistente em `atualizarPerfil`.
- Proteção contra divisão por zero em `CartaoModulo` para módulos sem lições.
- Liberação segura de recursos gráficos em `try/finally` em `lib/interface/perfil/foto.dart`.
- Guarda de índice em `CaminhoLicoes`, comparação completa de pontos (`listEquals`) no `CustomPainter` e recarga de progresso em `didUpdateWidget` ao trocar conta.
- Adicionado `/android/build/` ao `.gitignore`.

---

## [0.1.0] — Base inicial na `main` (`0ace397`)

### Adicionado
- Projeto Flutter (Android, Web e Windows) e repositório Git com `.gitignore` (#1).
- README com descrição, capturas, como rodar, arquitetura, roadmap e equipe (#2).
- Banco local SQLite com Drift (versões 1 a 3: usuários, sessões, perfil com foto e redes sociais, conquistas e progresso de lições) (#3, #4, #6).
- Fluxo de login, criação de conta e sessão persistente offline (#3).
- Estrutura inicial da trilha com Módulo 1 (5 lições) e Módulo 2 (bloqueado / *Lança em breve*) (#6).
- Perfil editável com recorte/redimensionamento de foto e aba de troféus com a conquista *Ponto de partida* (#4).

### Corrigido
- Contas que sumiam ao reabrir o app no Chrome: `rodar.bat` com perfil permanente do navegador; mensagens de login que dizem se o erro é no e-mail ou na senha; correção do e-mail pelo perfil (#5).
