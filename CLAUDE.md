# CLAUDE.md

Este arquivo fornece contexto e regras para o Claude Code (e assistentes compatíveis) ao trabalhar no repositório **FitTrilha** (`plataforma_fitness`).

## Postura e Padrão de Qualidade

- **Atuação Sênior (Código e UI/UX):** toda implementação de código e decisão de UI/UX deve ter nível **Sênior** (arquitetura limpa, ausência de duplicação, tratamento adequado de estados/erros, acessibilidade, responsividade e aderência às heurísticas de usabilidade).
- **Perfil Didático/Pedagógico:** na etapa de gamificação e construção de conteúdos, adotar abordagem didática e pedagógica voltada ao ensino de conceitos fitness, tendo `docs/tcc1/tcc1-erik-matheus-mazzuco.pdf` como referência permanente.

## Visão Geral

- **Projeto:** FitTrilha — plataforma educacional gamificada offline em Flutter/Dart para apoio ao aprendizado de conceitos fitness (TCC em Ciência da Computação, UTFPR Medianeira).
- **Persistência:** 100% local com **SQLite + Drift** (sem backend remoto, API ou autenticação em servidor).
- **Idioma do código:** identificadores, comentários, mensagens de UI e testes devem seguir o padrão em **português** adotado no repositório.

## Estrutura do Projeto

- `lib/main.dart`, `lib/app.dart`: ponto de entrada e configuração da aplicação.
- `lib/interface/`: camadas de UI (`acesso/`, `inicio/`, `licao/`, `perfil/`, `tema.dart`, `formulario.dart`, `icones_licao.dart`).
- `lib/dominio/`: modelos e regras de negócio (`conta.dart`, `modulo.dart`, `conquista.dart`, `rede_social.dart`).
- `lib/dados/`: acesso a dados, Drift (`banco/banco.dart`, `banco/banco.g.dart`), repositórios, hashing de senhas (`protetor_senha.dart`) e conteúdo da trilha (`trilha_inicial.dart`).
- `test/`: testes unitários e de widget (`contas_repositorio_test.dart`, `perfil_repositorio_test.dart`, `progresso_test.dart`, `rede_social_test.dart`, `widget_test.dart`).
- `docs/`: documentação do TCC (`docs/tcc1/`, `docs/equipe/`, `docs/everton/`).

## Regras de Desenvolvimento

1. **Separação de camadas:** não misture lógica de banco/Drift diretamente nos widgets de `lib/interface/`; use os repositórios em `lib/dados/` e modelos de `lib/dominio/`.
2. **Código gerado do Drift:** não edite `lib/dados/banco/banco.g.dart` manualmente. Sempre que modificar tabelas/DAOs em `lib/dados/banco/banco.dart`, execute:
   `dart run build_runner build --delete-conflicting-outputs`
3. **Princípios de gamificação do TCC:**
   - Priorize acompanhamento de progresso individual (sem rankings competitivos punitivos).
   - Respostas de quizzes/desafios devem trazer explicação curta do conceito, não apenas certo/errado.
   - Conteúdo tem caráter introdutório e educacional, sem prescrição de treinos ou dietas.
4. **Multiplataforma (`android`, `ios`, `web`, `windows`):** alterações que envolvam permissões ou recursos nativos devem contemplar Android e iOS (`ios/Runner/Info.plist`).
5. **Segurança e privacidade (LGPD):** senhas nunca são armazenadas em texto puro (usar `protetor_senha.dart`); fotos de perfil passam por recorte/redimensionamento em `lib/interface/perfil/foto.dart` para remover metadados EXIF; consentimento, exportação e eliminação de conta/dados locais devem permanecer funcionais.
6. **Issues, Changelog e Acompanhamento:** cada funcionalidade, ajuste, correção ou mudança deve possuir uma **Issue** no GitHub, ser registrada no **`CHANGELOG.md`** (na raiz do repositório) e reportada nas **atualizações semanais** enviadas ao orientador.

## Comandos de Verificação

Sempre execute antes de finalizar alterações no código:

```bash
flutter analyze
flutter test
```

Outros comandos úteis:
- `flutter pub get` — instalar/atualizar dependências
- `flutter run -d chrome` (ou `.\rodar.bat` no Windows) — executar na Web
- `flutter run` — executar em dispositivo/simulador iOS ou Android

Consulte também `AGENTS.md` e `README.md` para detalhes adicionais do projeto.
