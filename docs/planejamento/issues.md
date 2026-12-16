# Plano de Issues — FitTrilha (TCC)

Plano das Issues criadas no GitHub em 15/12/2026. Segue as regras da Seção 5 das orientações do Prof. Everton: uma Issue por funcionalidade, ajuste, correção ou mudança, com objetivo, ligação com o TCC e critérios de aceitação.

Os códigos `RF`/`RNF` ainda não existem: eles nascem na Issue #15. Até lá, cada Issue aponta a seção do TCC 1 que a justifica. Depois de criada a lista de requisitos, cada Issue ganha o seu código.

## Organização

**Marcos (milestones)**

| Marco | Conteúdo |
| --- | --- |
| M0 · Base entregue | O que já foi feito na `main` (Issues criadas já fechadas, para o histórico) |
| M1 · Revisão do orientador | Incorporar a branch `everton/revisao-orientacao-tcc` e corrigir o que o teste encontrou |
| M2 · Especificação do TCC | Diretrizes, requisitos, matriz de rastreabilidade, modelos de trilha e de dados |
| M3 · Protótipo completo | Módulo 2, desafios e conteúdo no banco |
| M4 · Avaliação técnica | Casos de teste, inspeção heurística e checklist de requisitos |
| M5 · Escrita do TCC 2 | Capítulos de resultados, avaliação e conclusão |

**Etiquetas (labels):** `feat`, `fix`, `docs`, `test`, `chore` (tipo) e `app`, `tcc` (onde o trabalho acontece).

---

## M0 · Base entregue (criar já fechadas)

### #1 chore: criar projeto Flutter e repositório
- **Entregue em:** `bfc4bdd`
- Projeto Flutter 3.47.9 / Dart 3.13.7 (Quadro 3 do TCC 1), plataformas Android, Web e Windows, `.gitignore`.

### #2 docs: README do projeto
- **Entregue em:** `7404887`, `446a8ac`
- Descrição, capturas, como rodar, arquitetura, roadmap e equipe.

### #3 feat: banco local e acesso com conta
- **Entregue em:** `d504716`
- **TCC 1:** Seção 3.1.2 (SQLite + Drift, sem servidor).
- Criar conta e entrar com e-mail e senha guardada como hash (Argon2id no aparelho, PBKDF2 no navegador). Sessão salva.

### #4 feat: perfil editável e aba de troféus
- **Entregue em:** `7bf947b`
- **TCC 1:** Seções 2.1.2 e 2.1.4 (conquistas ligadas à aprendizagem).
- Foto (recortada, sem metadados), redes sociais validadas, troféu "Ponto de partida".

### #5 fix: contas sumindo no Chrome e erro de login
- **Entregue em:** `edcdeee`
- `rodar.bat` com perfil permanente do Chrome; mensagens de login que dizem se o erro é no e-mail ou na senha; correção do e-mail no perfil.

### #6 feat: trilha interativa do Módulo 1
- **Entregue em:** `0ace397`
- **TCC 1:** Seção 2.3 (trilha como sequência de módulos com objetivos).
- Trilha ondulada, 5 lições adaptadas do Guia de Atividade Física (2021) com fonte e página, liberação em ordem e progresso salvo.

---

## M1 · Revisão do orientador

### #7 chore: incorporar a branch de revisão do orientador
- **Objetivo:** trazer para a `main` o trabalho da branch `everton/revisao-orientacao-tcc` (Opção B das orientações).
- **Situação:** juntada na `main` em `dfc68db`. Falta o que está abaixo para fechar.
- **TCC 1:** Seções 3.2.4 e 3.2.5.
- **Conteúdo da branch:** iOS; quiz do Módulo 1 com feedback; níveis e pontos; os 4 troféus; navegação em 4 abas; ícone, splash e onboarding; LGPD (aviso, consentimento, exportar e excluir dados); melhorias de engenharia; `AGENTS.md`, `CLAUDE.md`, `CHANGELOG.md`.
- **Critérios de aceitação:**
  - [x] `flutter analyze` sem problemas e `flutter test` passando (0 problemas, 40/40 com Flutter 3.47.9).
  - [x] Contas, perfil e progresso existentes continuam acessíveis (testado com uma cópia dos dados reais: migração v3 → v5 sem perdas).
  - [ ] Roteiro de testes manuais da Seção 2 das orientações executado e registrado.
  - [ ] `CHANGELOG.md` atualizado com o número desta Issue.

### #8 fix: texto "Próximo passo" repetido no Início
- **Encontrado no teste:** o cartão mostra o título "Próximo passo" e, logo abaixo, "Próximo passo: concluir o quiz do módulo 1".
- **TCC 1:** heurística de design estético e minimalista (Seção 2.5).
- **Critério de aceitação:** [ ] o rótulo aparece uma vez só, em todas as situações do cartão.

### #9 fix: pedir o consentimento LGPD de contas criadas antes da versão 5 do banco
- **Encontrado no teste:** uma conta criada antes da revisão entrou direto, sem ver o Aviso de Privacidade. O consentimento dela só pode ser dado se a pessoa achar o botão "Confirmar consentimento" em Perfil → Privacidade e dados.
- **Critérios de aceitação:**
  - [ ] Ao entrar com uma conta sem consentimento registrado, o app mostra o Aviso de Privacidade e pede o aceite antes de continuar.
  - [ ] Recusar permite sair ou excluir a conta.
  - [ ] Teste automatizado cobrindo o caso.

### #10 chore: definir a versão do Flutter e fixar as dependências
- **Situação:** a branch foi feita no Flutter 3.50.2 e funciona no 3.47.9, que é o do Quadro 3. O `material_ui` está como `any` no `pubspec.yaml`.
- **Critérios de aceitação:**
  - [ ] Decidir entre manter o 3.47.9 ou atualizar (e registrar o motivo).
  - [ ] Trocar `material_ui: any` por uma faixa de versão (ex.: `^1.13.0`).
  - [ ] `pubspec.lock` gerado na versão escolhida.
  - [ ] Quadro 3 do TCC atualizado, se a versão mudar.

### #11 chore: limpar a configuração do VS Code
- `.vscode/settings.json` só tem uma opção de Java, que o projeto não usa; `launch.json` tem configurações repetidas.
- **Critério de aceitação:** [ ] manter só o que serve ao projeto (rodar normal, profile e release).

### #12 docs: conferir as explicações do quiz com a fonte
- A explicação da pergunta sobre flexibilidade fala em "amplitude dos movimentos", o que não está no Guia (p. 9).
- **Critério de aceitação:** [ ] toda explicação do quiz é sustentada pela fonte citada; o que vier de outra fonte ganha a referência.

### #13 docs: adotar CHANGELOG e atualização semanal
- **Origem:** Seções 5.2 e 5.3 das orientações.
- **Critérios de aceitação:**
  - [ ] Toda Issue fechada aparece no `CHANGELOG.md`.
  - [ ] Primeira atualização semanal enviada ao orientador, no modelo da Seção 5.3.

### #36 fix: ícone vazio na tela de abertura
- **Encontrado no roteiro de testes da #7:** na tela verde de abertura, o quadrado do ícone aparece vazio enquanto o app carrega.
- **Critérios de aceitação:**
  - [ ] O ícone aparece na splash desde o primeiro quadro, ou a splash não mostra a moldura vazia.
  - [ ] Conferido no Chrome com o cache limpo.

---

## M2 · Especificação do TCC

### #14 docs: diretrizes de gamificação a partir da literatura
- **TCC 1:** objetivo específico 1; Seção 3.2.2.
- **Critérios de aceitação:**
  - [ ] Lista de diretrizes (D01, D02...) com a fonte de cada uma (ex.: Bai et al., 2024 → priorizar a evolução individual).
  - [ ] Registrada em `docs/` e citável no TCC 2.

### #15 docs: requisitos funcionais e não funcionais
- **TCC 1:** Seção 3.2.2 (requisitos verificáveis, com códigos RF01, RNF01...).
- **Critérios de aceitação:**
  - [ ] Cada diretriz gera pelo menos um requisito.
  - [ ] Cada requisito é verificável (dá para dizer se foi atendido).
  - [ ] As Issues abertas recebem o código do requisito que atendem.

### #16 docs: matriz de rastreabilidade
- **TCC 1:** Quadro 4 e Seção 3.1.4.
- **Critério de aceitação:** [ ] tabela Diretriz → Fonte → Requisito → Funcionalidade → Verificação, preenchida para tudo o que já existe no app.

### #17 docs: modelo de conteúdo das trilhas
- **TCC 1:** objetivo específico 2; Seções 2.4 e 3.2.3.
- **Critérios de aceitação:**
  - [ ] Inventário dos temas candidatos com fonte e justificativa.
  - [ ] Módulos com objetivo (verbo + complemento), lições, quiz, desafios e critério de progressão.
  - [ ] Justificativa da ordem (dependência entre conceitos) e do recorte implementado.

### #18 docs: modelo de dados
- **TCC 1:** Seção 3.1.4 (diagrama com trilha, módulo, quiz, pergunta, alternativa, conquista e progresso).
- **Critério de aceitação:** [ ] diagrama entidade-relacionamento que bate com o banco atual (versão 5).

### #19 docs: decisão sobre comparação social e rankings
- **TCC 1:** Seções 2.1.3 e 2.1.4 (a decisão sobre rankings fica para a especificação).
- **Critério de aceitação:** [ ] decisão registrada (hoje: sem ranking) com base em Bai et al. (2024) e Hamari e Koivisto (2015).

### #20 docs: justificar níveis e pontos
- A branch do orientador criou níveis e pontos. O TCC 1 alerta para pontos sem significado (Zuckerman e Gal-Oz, 2014; Johnson et al., 2016).
- **Critério de aceitação:** [ ] regra de pontuação documentada, mostrando que cada ponto vem de um marco de aprendizagem.

---

## M3 · Protótipo completo

### #21 docs: fontes e conteúdo do Módulo 2 (Grupos musculares)
- O Guia de Atividade Física não trata de grupos musculares. É preciso escolher fontes técnico-científicas antes de escrever o conteúdo.
- **TCC 1:** Seção 3.2.3.
- **Critério de aceitação:** [ ] fontes escolhidas e aprovadas pelo orientador; objetivo e lições definidos no modelo de trilhas #17.

### #22 feat: lições do Módulo 2
- **Critérios de aceitação:**
  - [ ] Lições com objetivo, conteúdo com fonte e página, e "Para lembrar".
  - [ ] Progresso salvo e liberação em ordem, como no Módulo 1.

### #23 feat: quiz do Módulo 2
- **Critério de aceitação:** [ ] mesmo padrão do quiz do Módulo 1: feedback explicativo, critério mínimo e indicação do que revisar.

### #24 feat: liberar o Módulo 2 pela aprovação no quiz do Módulo 1
- **TCC 1:** Seção 2.3 (critérios de desbloqueio).
- **Critérios de aceitação:**
  - [ ] Módulo 2 bloqueado até a aprovação, com aviso claro do que falta.
  - [ ] Teste automatizado do desbloqueio.

### #25 feat: desafios
- O objetivo específico 3 do TCC 1 promete desafios, e o app ainda não tem nenhum.
- **Critérios de aceitação:**
  - [ ] Definição pedagógica do que é um desafio no app (ex.: aplicar um conceito ao próprio dia, como classificar as atividades da semana por domínio e intensidade), sem prescrever treino.
  - [ ] Pelo menos um desafio por módulo, ligado a um objetivo de aprendizagem.
  - [ ] Conclusão registrada no banco e refletida no progresso.

### #26 feat: guardar o conteúdo das trilhas no banco
- **TCC 1:** Seção 3.1.2 diz que o SQLite guarda o conteúdo das trilhas (módulos, quizzes e perguntas). Hoje o conteúdo está no código (`trilha_inicial.dart`).
- **Critério de aceitação:** [ ] conteúdo carregado do banco (com carga inicial) **ou** decisão registrada de mantê-lo no código, com justificativa, e o texto do TCC ajustado.

### #27 test: validar no Android
- O app só foi testado no Chrome e, pelo orientador, no simulador iOS.
- **Critério de aceitação:** [ ] app rodando em emulador ou aparelho Android, com escolha de foto, abertura de links e persistência funcionando.

---

## M4 · Avaliação técnica

### #28 test: roteiro de casos de teste funcionais
- **TCC 1:** Seção 3.2.6 (código, requisito, entrada, passos, esperado, observado, situação).
- **Critérios de aceitação:**
  - [ ] Casos para trilhas, quizzes, desafios, níveis, conquistas e progressão.
  - [ ] Casos de persistência: fechar e reabrir, refazer quiz, não duplicar registros.

### #29 test: executar os casos de teste e registrar
- **Critério de aceitação:** [ ] resultado de cada caso registrado, com evidência (captura) e situação (aprovado ou reprovado).

### #30 docs: inspeção heurística
- **TCC 1:** Seções 2.5 e 3.2.6 (heurísticas de Nielsen, escala de severidade 0 a 4).
- **Critérios de aceitação:**
  - [ ] Ficha preenchida para as 6 jornadas do roteiro: acessar uma trilha; abrir um módulo; responder a um quiz; ver o feedback; fazer um desafio; consultar conquistas, nível e progresso.
  - [ ] Uma Issue `fix` aberta para cada problema de severidade 3 ou 4.

### #31 docs: checklist de atendimento aos requisitos
- **Critério de aceitação:** [ ] cada requisito classificado como atendido, parcialmente atendido ou não atendido, com evidência.

---

## M5 · Escrita do TCC 2

### #32 docs: atualizar Quadros 2 e 3 de materiais
- O Quadro 2 cita Windows 11 Home 25H2; a máquina usada no desenvolvimento roda Windows 10 Pro. O Quadro 3 precisa das versões finais (Flutter, Drift, SQLite e pacotes).
- **Critério de aceitação:** [ ] quadros batendo com o ambiente real.

### #33 docs: capítulo de desenvolvimento e resultados
- **Critério de aceitação:** [ ] arquitetura, telas, regras de gamificação e evolução do protótipo, com referência às Issues e ao CHANGELOG.

### #34 docs: capítulo de avaliação
- **Critério de aceitação:** [ ] resultados dos testes funcionais, da inspeção heurística e do checklist, com as limitações (autoinspeção, sem testes com usuários).

### #35 docs: conclusão e trabalhos futuros
- **Critério de aceitação:** [ ] retomada dos objetivos, limitações e trabalhos futuros (ex.: testes com usuários, sincronização).
