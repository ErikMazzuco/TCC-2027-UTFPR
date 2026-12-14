# AGENTS.md — Guia para Agentes no Projeto FitTrilha

Este arquivo orienta agentes de IA que atuam no repositório **FitTrilha** (`plataforma_fitness`), um protótipo de plataforma educacional gamificada offline em Flutter/Dart desenvolvido como TCC em Ciência da Computação na UTFPR Medianeira.

## 1. Visão Geral, Postura e Princípios do TCC

- **Postura Sênior obrigatória (Código e UI/UX):** Toda entrega — seja arquitetura, implementação Dart/Flutter, modelagem de dados ou design de UI/UX — deve seguir padrão de **Engenharia Sênior**: código limpo, coeso, sem duplicação, bem testado, acessível, responsivo e com atenção rigorosa à usabilidade (heurísticas de Nielsen e ISO 9241-11).
- **Perfil Didático/Pedagógico na Gamificação:** Toda decisão envolvendo trilhas, quizzes, desafios, níveis, conquistas e feedback deve adotar postura **didática e pedagógica** alinhada ao contexto fitness educacional, consultando sempre que necessário a fundamentação em `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf`.
- **Objetivo:** Organizar e ensinar conceitos básicos do universo fitness em trilhas educacionais gamificadas (foco educacional, não monitoramento de exercícios).
- **Escopo offline:** Todos os dados (contas, sessão, perfil, conquistas, progresso e trilhas) ficam armazenados localmente com **SQLite + Drift**. Não há servidor remoto, API externa ou sincronização entre dispositivos.
- **Diretrizes pedagógicas e de gamificação (TCC 1):**
  - Priorizar **progresso individual**; evitar competição acentuada/rankings punitivos.
  - Oferecer **feedback explicativo curto** nas respostas, não apenas "certo" ou "errado".
  - Vincular cada mecânica (trilhas, quizzes, desafios, níveis, conquistas) a um **objetivo de aprendizagem**.
  - Conteúdos têm caráter introdutório e conceitual (baseados no Guia de Atividade Física para a População Brasileira / OMS), sem prescrição individualizada de treino ou alimentação.

## 2. Arquitetura do Código (`lib/`)

Respeite a separação em três camadas:

- `lib/main.dart` e `lib/app.dart`: inicialização e configuração raiz do aplicativo.
- `lib/interface/`: telas, widgets reutilizáveis e tema (`tema.dart`, `formulario.dart`, `icones_licao.dart`), organizados por área:
  - `acesso/`: login, criação de conta, campo de senha e estrutura base.
  - `inicio/`: tela inicial, trilha ondulada (`caminho_licoes.dart`), cartões e detalhes de módulos.
  - `licao/`: exibição das páginas da lição e conclusão.
  - `perfil/`: visualização, edição de perfil, seleção/recorte de foto, redes sociais e aba de troféus.
- `lib/dominio/`: entidades e regras de negócio puras (`conta.dart`, `modulo.dart`, `conquista.dart`, `rede_social.dart`), sem dependência de Flutter UI quando possível.
- `lib/dados/`: persistência e repositórios:
  - `banco/banco.dart` e `banco/banco.g.dart` (código gerado pelo Drift).
  - `contas_repositorio.dart`, `progresso_repositorio.dart`, `conquistas_repositorio.dart`.
  - `protetor_senha.dart` (hash com sal aleatório; nunca salvar senha em texto puro).
  - `trilha_inicial.dart` (conteúdo inicial da trilha).

## 3. Comandos Essenciais

```bash
# Instalar dependências
flutter pub get

# Análise estática (deve passar sem erros ou avisos)
flutter analyze

# Executar suíte de testes
flutter test

# Regenerar código do Drift após alterar tabelas em lib/dados/banco/banco.dart
dart run build_runner build --delete-conflicting-outputs

# Executar no Chrome (macOS/Linux)
flutter run -d chrome

# Executar no iPhone/Simulador iOS
flutter run
```

> No Windows, prefira `.\rodar.bat` para manter o perfil persistente do Chrome em `.perfil-chrome/`.

## 4. Convenções e Cuidados

- **Idioma:** código (nomes de arquivos, classes, variáveis, comentários), textos de interface e testes são escritos em **português**.
- **Drift:** nunca edite `lib/dados/banco/banco.g.dart` manualmente; altere `banco.dart` e rode `build_runner`.
- **Plataformas (`android/`, `ios/`, `web/`, `windows/`):** ao adicionar pacotes que exijam permissões nativas (como `image_picker` ou `url_launcher`), atualize tanto `AndroidManifest.xml` quanto `ios/Runner/Info.plist`.
- **Responsividade:** mantenha compatibilidade com telas pequenas e fontes ampliadas (verifique com os testes em `test/widget_test.dart`).
- **Verificação obrigatória:** após qualquer alteração em código Dart, execute `flutter analyze` e `flutter test` antes de concluir.
- **Gestão de Issues, Changelog e Acompanhamento:**
  - Toda funcionalidade, ajuste, correção ou mudança deve estar vinculada a uma **Issue** no GitHub (referenciada nos commits/PRs, ex.: `Ref #12` ou `Closes #12`).
  - Toda mudança entregue deve ser registrada no arquivo **`CHANGELOG.md`** na raiz do repositório (padrão *Keep a Changelog* em português: *Adicionado*, *Alterado*, *Corrigido*, *Removido*), facilitando a leitura e o acompanhamento pelo orientador.
  - O estudante deve enviar **atualizações semanais** ao orientador resumindo as issues concluídas, o changelog atualizado e os próximos passos.
- **Documentação:** artefatos do TCC ficam em `docs/` (`docs/tcc1/`, `docs/equipe/`, `docs/everton/`).
