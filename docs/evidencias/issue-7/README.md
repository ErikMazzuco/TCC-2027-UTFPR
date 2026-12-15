# Roteiro de testes manuais da revisão do orientador (#7)

Execução do roteiro da Seção 2 de `docs/everton/orientacoes-para-erik.pdf`.

- **Data:** 15/12/2026
- **Versão testada:** `main` em `5a5ab58` (revisão do orientador + correções #8 e #9)
- **Ambiente:** Windows 10 Pro, Flutter 3.47.9 / Dart 3.13.7, Chrome (perfil limpo), tela de 375 × 812
- **Conta:** conta de teste criada no próprio roteiro e excluída no fim

| # | Item do roteiro | Resultado | Evidência |
| --- | --- | --- | --- |
| 1 | Abertura e primeiro acesso: tela verde, apresentação de 3 etapas (Próximo, Voltar, Ler Aviso de Privacidade, Começar) | Aprovado, com observação: o ícone aparece vazio na tela verde (#36) | [01](01-abertura.png), [02](02-apresentacao-1.png), [04](04-apresentacao-3.png), [05](05-aviso-privacidade.png) |
| 2 | Cadastro com LGPD: bloqueia sem o consentimento e orienta; cria a conta depois de marcar | Aprovado | [07](07-cadastro-sem-consentimento.png), [08](08-conta-criada-inicio.png) |
| 3 | Navegação: 4 abas; sair da Trilha por "Voltar ao início" (←) e pela barra inferior | Aprovado | [09](09-aba-trilha.png) |
| 4 | Lição: contador 1/3, "Objetivo desta lição" na 1ª página, confirmação ao fechar no meio, "Para lembrar" na última | Aprovado | [10](10-licao-pagina-1.png), [11](11-licao-confirma-fechar.png), [12](12-licao-para-lembrar.png) |
| 5 | Quiz: errando 1, feedback imediato e "Vale revisar na trilha"; refazendo com 5/5, sem duplicar e com os 4 troféus mantidos depois de fechar à força e reabrir | Aprovado | [16a](16-quiz-erro-feedback.png), [16b](16-quiz-erro-resultado.png), [17](17-quiz-5de5-resultado.png), [20](20-reaberto-inicio.png), [21](21-reaberto-trofeus.png) |
| 6 | LGPD no Perfil: exportar os dados (JSON) e excluir a conta; o login antigo deixa de existir | Aprovado | [23](23-central-privacidade.png), [24](24-exportar.png), [25](25-excluir-confirma.png), [27](27-login-apos-excluir.png) |

## Detalhes

- **Item 5, sem duplicação:** depois de duas tentativas, o JSON exportado tem um único registro do quiz, com `"tentativas": 2` e `"melhorAcertos": 5`. O Início mostra 1/1 quiz e 4/4 troféus.
- **Item 6, exportação:** o JSON traz nome, e-mail, redes, consentimento e progresso. O hash e o sal da senha não entram (conferido no código de `exportarDadosJson` e no teste `contas_repositorio_test.dart`).
- **Item 6, exclusão:** depois de excluir, entrar com o mesmo e-mail e senha mostra "Não há conta com este e-mail neste aparelho".

## Fora do escopo desta execução

- iPhone e Android (só o Chrome foi testado).
- Botão "Copiar JSON": no navegador sem janela usado no teste, a leitura da área de transferência é bloqueada.
