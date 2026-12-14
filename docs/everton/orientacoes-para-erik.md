# Orientações de Revisão e Acompanhamento — FitTrilha (TCC)

**De:** Prof. Dr. Everton Coimbra de Araujo (Orientador)  
**Para:** Erik Matheus Mazzuco  
**Branch de revisão:** `everton/revisao-orientacao-tcc` (criada a partir da `main` em `0ace397`)  
**Registro completo dos prompts executados:** [`docs/everton/prompts.md`](prompts.md)  
**Referência pedagógica utilizada:** [`docs/tcc1/tcc1-erik-matheus-mazzuco.pdf`](../tcc1/tcc1-erik-matheus-mazzuco.pdf)

---

## 1. Objetivo deste documento

Este documento reúne a análise de tudo o que foi testado e evoluído em uma **branch separada (`everton/revisao-orientacao-tcc`)** a partir do seu código atual na `main`.

Nada foi alterado diretamente na sua `main` justamente para que você possa:
1. **Baixar e testar** a branch `everton/revisao-orientacao-tcc` no seu ambiente;
2. **Avaliar criticamente** as melhorias de engenharia, UI/UX, iOS, gamificação pedagógica e LGPD;
3. **Decidir como incorporar** na sua própria branch — seja aproveitando trechos/commits daqui, seja reproduzindo os prompts registrados em [`docs/everton/prompts.md`](prompts.md) no seu ambiente;
4. **Adotar o fluxo de acompanhamento da orientação** (Issues + `CHANGELOG.md` + atualizações semanais), detalhado na Seção 5.

---

## 2. Como baixar e testar a nova branch no seu ambiente

```bash
# 1. Atualizar referências remotas e trocar para a branch de revisão
git fetch origin
git checkout everton/revisao-orientacao-tcc

# 2. Instalar dependências e verificar a qualidade técnica
flutter pub get
flutter analyze
flutter test

# 3. Executar o aplicativo
# No Windows (recomendado para manter o perfil local do Chrome):
.\rodar.bat

# No macOS / Linux (Chrome):
flutter run -d chrome

# Em emulador Android ou iPhone/Simulador iOS:
flutter run
```

> **Atenção à versão do Flutter SDK (Prompt 6 e Prompt 7):**  
> Seu ambiente do TCC 1 está documentado no **Flutter `3.47` / Dart `3.13.7`**, enquanto esta revisão foi executada no **Flutter `3.50.2` / Dart `3.14.2`**. No Flutter 3.50.2, `package:flutter/material.dart` passou a gerar aviso de depreciação em favor do pacote `material_ui` (adicionado em `pubspec.yaml`).  
> Caso o `flutter pub get` no seu Windows apresente alguma incompatibilidade de SDK ou pacote, rode `flutter upgrade` para atualizar para a versão estável mais recente (e lembre-se de atualizar o Quadro 3 de ferramentas no TCC 2 se mudar de versão).

### Roteiro sugerido de testes manuais na branch

1. **Abertura e primeiro acesso:** observe o ícone do app, a Launch Screen verde (`#0B6E4F`), a Splash Screen animada e o **Onboarding** de 3 etapas (teste *Próximo*, *Voltar*, *Ler Aviso de Privacidade* e *Começar*).
2. **Cadastro com LGPD:** tente criar conta sem marcar o consentimento LGPD (deve bloquear e orientar), leia o *Aviso de Privacidade*, marque o consentimento e crie a conta.
3. **Navegação principal:** explore a barra inferior (**Início**, **Trilha**, **Troféus** e **Perfil**). Entre na **Trilha** e verifique a saída imediata pelo botão **Voltar ao início (`←`)** e pela barra inferior.
4. **Lições pedagógicas:** abra uma lição do Módulo 1 e verifique o contador de páginas (`1/3`), o cartão *"Objetivo desta lição"* na 1ª página, a confirmação ao fechar no meio da leitura e o cartão *"Para lembrar"* na última página.
5. **Quiz do Módulo 1 e Troféus:** conclua as 5 lições para liberar o **Quiz do módulo**. Erre propositalmente 1 pergunta para ver o **feedback explicativo imediato** e a lista *"Vale revisar na trilha"*. Refaça o quiz acertando 5/5 e confira se não houve duplicação e se todos os **4 troféus** foram desbloqueados na aba **Troféus** e mantidos após fechar/reabrir o app.
6. **Direitos LGPD no Perfil:** acesse **Perfil → Privacidade e dados (LGPD)**, teste **Exportar meus dados (JSON)** e, por fim, teste **Excluir minha conta e dados** confirmando que o login anterior deixa de existir no aparelho.

---

## 3. Análise consolidada dos prompts executados (`docs/everton/prompts.md`)

Ao longo de **14 prompts**, o trabalho partiu da organização do ambiente e da leitura do TCC 1 até uma revisão completa de código, experiência de uso, gamificação pedagógica e conformidade legal. Abaixo está o resumo estruturado por eixo:

### 3.1 Organização, documentação e suporte a agentes (Prompts 1, 2, 3, 8 e 9)
- Inclusão do PDF do TCC 1 em `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf` como fonte de verdade permanente para o projeto.
- Criação de `AGENTS.md` e `CLAUDE.md` na raiz do repositório, documentando:
  - Arquitetura em 3 camadas (`interface/`, `dominio/`, `dados/`);
  - Escopo 100% offline com SQLite + Drift;
  - Postura obrigatória de **Engenharia e UI/UX Sênior**;
  - **Perfil didático/pedagógico** para gamificação ancorado no TCC 1;
  - Comandos obrigatórios de validação (`flutter analyze` e `flutter test`).

### 3.2 Multiplataforma (iOS), editor e atualização de dependências (Prompts 4, 5, 6 e 7)
- Geração da plataforma **iOS** (`ios/`, bundle `br.edu.utfpr.plataformaFitness`), configuração da permissão `NSPhotoLibraryUsageDescription` em `ios/Runner/Info.plist` (evitando crash ao abrir a galeria no iPhone) e validação do build no simulador iOS.
- Criação de `.vscode/launch.json` para facilitar a execução/depuração direta no editor.
- Resolução dos 20 avisos `deprecated_member_use` na guia *Problems* via `dart fix --apply` (`package:material_ui/material_ui.dart`) e diagnóstico completo de versões de SDK e pacotes desatualizados (`cupertino_icons`, `drift`, `material_ui`).

### 3.3 Engenharia Sênior, Performance e Persistência Offline (Prompt 10)
- `WidgetsFlutterBinding.ensureInitialized()` antes da abertura do banco em `lib/main.dart`.
- **Argon2id fora da thread principal (`compute`)** em `lib/dados/protetor_senha.dart`: evita travamento das animações de login/cadastro em celulares (Android/iOS).
- **Integridade transacional:** checagem de e-mail duplicado dentro da transação em `ContasRepositorio.criar` (elimina condição de corrida) e proteção contra conta ausente em `atualizarPerfil`.
- **Robustez visual e de memória:** proteção contra divisão por zero em `CartaoModulo`, descarte seguro de recursos gráficos em `try/finally` em `foto.dart`, guarda de índice em `CaminhoLicoes`, `listEquals` no `CustomPainter` e recarga em `didUpdateWidget` na troca de conta.
- **Evolução limpa do banco SQLite/Drift (v3 → v4 → v5):** migrações testadas preservando contas criadas desde a v1, v2 e v4.

### 3.4 Gamificação Pedagógica do Módulo 1 alinhada ao TCC 1 (Prompt 10)
Com base nas referências do seu TCC 1 (*Anderson & Krathwohl*, *Roediger & Karpicke*, *Hattie & Timperley*, *Ryan & Deci*, *Bai et al.*, *Zuckerman & Gal-Oz* e *Guia de Atividade Física para a População Brasileira*):
- **Lições mais didáticas:** cada lição do Módulo 1 passou a ter **objetivo de aprendizagem** (verbo + complemento) na 1ª página e quadro **"Para lembrar"** na última página.
- **Quiz do Módulo 1 funcional (`TelaQuiz`):** 5 perguntas cobrindo as 5 lições, critério mínimo de 4/5, seleção + confirmação em 2 passos, **feedback explicativo curto imediato** (tanto ao acertar quanto ao errar, em tom construtivo) e sugestão automática das lições que valem revisão.
- **Persistência sem duplicação (Seção 3.2.6 do TCC):** tabela `ResultadosQuiz` com chave composta `(usuarioId, quiz)` — refazer o quiz atualiza tentativas e preserva melhor marca e aprovação sem duplicar linhas.
- **Progresso individual sem ranking punitivo:** criação do `PainelProgresso` com níveis pedagógicos (`NivelAprendizagem`) e pontos vinculados exclusivamente a marcos reais de aprendizagem.
- **Troféus ativos:** desbloqueio real dos 4 troféus previstos (`Ponto de partida`, `Primeira resposta`, `Na ponta da língua` e `Base formada`).
- **Aviso educativo explícito:** incluído no Dashboard, na Trilha, nos Detalhes do Módulo e no Perfil (Seções 2.4 e 3.2.3 do TCC).

### 3.5 Identidade Visual, Launch/Splash Screen, Onboarding e LGPD (Prompt 12)
- **Ícone oficial do FitTrilha** criado e aplicado em iOS, Android, Web e Windows (`assets/icon/fittrilha_icon.png`), com nome padronizado para **FitTrilha** em todas as plataformas.
- **Launch Screen nativa + Splash Screen em Flutter** no verde `#0B6E4F`, eliminando o flash branco inicial.
- **Onboarding de 3 etapas (`TelaOnboarding`)** persistido em SQLite (`ConfiguracoesApp`) no primeiro acesso e revisável pelo Login ou Perfil.
- **Regularização completa com a LGPD (Lei nº 13.709/2018):**
  - Aviso de Privacidade claro acessível antes e depois do cadastro;
  - Consentimento expresso obrigatório (checkbox desmarcado por padrão) com registro de data e versão (`Art. 7º, I` e `Art. 8º, § 2º`);
  - **Central de Privacidade e Direitos (`Art. 18`)** no Perfil: resumo dos dados locais, **exportação em JSON** (sem hash/sal de senha) e **exclusão definitiva da conta e dados** em cascata (`ON DELETE CASCADE`).

### 3.6 Arquitetura de Navegação — Saindo da Trilha com Liberdade (Prompts 11 e 13)
Durante o teste prático no simulador iOS, identificou-se uma violação real da **Heurística #3 de Nielsen (Controle e liberdade do usuário)**: como a trilha era a própria tela inicial e rolava até o fim, quem não quisesse continuar a trilha sentia-se "preso" nela.
- Solução alinhada à **Seção 3.2.4 do TCC**: separação entre **Início (Dashboard)** e **Trilha**, com `NavigationBar` permanente em **4 abas** (**Início**, **Trilha**, **Troféus** e **Perfil**), botão **Voltar ao início (`←`)** e **Ir para o topo** na Trilha, além de retorno ao Início pelo botão voltar do sistema.

### Tabela rápida de rastreabilidade dos prompts

| Prompts | Eixo | Principais arquivos |
| --- | --- | --- |
| 1–3 | Estrutura `docs/` e TCC 1 | `docs/everton/prompts.md`, `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf` |
| 4–7 | iOS, `.vscode/launch.json`, `material_ui`, versões | `ios/`, `.vscode/launch.json`, `pubspec.yaml` |
| 8–9 | Diretrizes Sênior e pedagógicas para agentes | `AGENTS.md`, `CLAUDE.md` |
| 10 | Engenharia Sênior, Quiz Módulo 1, níveis, troféus | `lib/dominio/{quiz,progresso,modulo,conquista}.dart`, `lib/dados/`, `lib/interface/quiz/tela_quiz.dart` |
| 11, 13 | Navegação 4 abas (Dashboard + Trilha + Troféus + Perfil) | `lib/interface/inicio/{tela_inicio,aba_dashboard,aba_trilha}.dart`, `lib/interface/perfil/tela_perfil.dart` |
| 12 | Ícones, Launch/Splash, Onboarding e LGPD | `assets/icon/`, `ios/`, `android/`, `web/`, `windows/`, `lib/interface/{splash,onboarding,privacidade}/` |
| 14 | Branch, Changelog, Issues e rotina de orientação | `CHANGELOG.md`, `docs/everton/orientacoes-para-erik.md` |

**Qualidade verificada na branch:** `flutter analyze` com **0 problemas**, **40/40 testes automatizados passando** (incluindo responsividade em 320×480 com fonte 1,3× e migrações do banco) e build de simulador iOS concluído com sucesso.

---

## 4. Como você pode aplicar isso na sua branch

Você tem total autonomia para escolher a estratégia que fizer mais sentido para o seu fluxo de trabalho:

- **Opção A — Reproduzir passo a passo na sua branch (mais didático):** use [`docs/everton/prompts.md`](prompts.md) como roteiro, executando e ajustando os prompts no seu ambiente em ciclos curtos (uma Issue por entrega, validando com `flutter analyze` e `flutter test` a cada passo).
- **Opção B — Incorporar a partir da branch de revisão:** crie uma branch sua a partir da `main` (ou mescle `everton/revisao-orientacao-tcc` após revisar cada módulo e abrir as Issues correspondentes), mantendo o histórico limpo e rastreável para a escrita do TCC 2.

> **Sugestão de próximos passos naturais após validar esta entrega:**
> 1. Modelar e implementar o **Módulo 2 (Grupos musculares)** com suas lições, quiz e critério real de desbloqueio a partir da aprovação no Quiz do Módulo 1;
> 2. Montar a **Matriz de Rastreabilidade** (Quadro 4 do TCC 1) ligando cada diretriz/requisito (`RF`/`RNF`) às funcionalidades e testes;
> 3. Executar e documentar a **Inspeção Heurística de Usabilidade** e o **Checklist de Requisitos** (Seção 3.2.6 do TCC 1).

---

## 5. Regras obrigatórias de organização e acompanhamento do TCC

Para facilitar a leitura, a rastreabilidade exigida na metodologia do TCC (Seção 3.2.5) e o meu acompanhamento como orientador, adote **a partir de agora** três práticas permanentes:

### 5.1 Uma Issue para cada funcionalidade, ajuste, correção ou mudança
Toda tarefa — seja uma nova tela, um ajuste visual, uma correção de bug, uma mudança no banco ou uma atualização de documentação — deve ter uma **Issue aberta no GitHub** antes da implementação:
- **Título claro:** ex. `feat: implementar lições do Módulo 2 (Grupos musculares)` ou `fix: ajustar rolagem do quiz em telas pequenas`.
- **Corpo da Issue:** objetivo, requisito do TCC relacionado (ex.: `RF03`, `RNF02`), critérios de aceitação e evidências/capturas ao concluir.
- **Vínculo no Git:** mencione o número da Issue nos commits e Pull Requests (ex.: `Ref #12` ou `Closes #12`).

### 5.2 Registro contínuo no `CHANGELOG.md`
O arquivo [`CHANGELOG.md`](../../CHANGELOG.md) na raiz do repositório deve ser atualizado **em toda entrega concluída**, agrupando os itens nas seções *Adicionado*, *Alterado*, *Corrigido* e *Removido* e indicando sempre o número da Issue correspondente.

Exemplo de entrada:
```markdown
## [Não publicado]

### Adicionado
- Lições e quiz do Módulo 2 (Grupos musculares) com desbloqueio após aprovação no Módulo 1 (#14).

### Corrigido
- Ajuste de contraste no botão secundário em telas pequenas (#15).
```

### 5.3 Atualizações semanais para o orientador
Envie **uma atualização por semana** com um resumo objetivo do andamento do projeto. Você pode usar este modelo curto:

```markdown
**Atualização semanal — FitTrilha (DD/MM/AAAA)**

- **Concluído na semana (Issues):**
  - #12 — [Descrição curta]
  - #13 — [Descrição curta]
- **Changelog atualizado:** Sim (link/commit)
- **Testes e análise estática:** `flutter analyze` (0 avisos) · `flutter test` (XX/XX passando)
- **Dúvidas ou bloqueios:** [Listar, se houver]
- **Plano para a próxima semana (Issues previstas):**
  - #14 — [Descrição curta]
```
