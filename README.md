<div align="center">

# FitTrilha

**Aprenda os conceitos por trás do treino, um módulo de cada vez.**

Plataforma educacional gamificada para apoio ao aprendizado de conceitos fitness.<br>
Trabalho de Conclusão de Curso em Ciência da Computação, UTFPR Medianeira.

![Flutter 3.50.3](https://img.shields.io/badge/Flutter-3.50.3-0B6E4F?logo=flutter&logoColor=white)
![Dart 3.14.3](https://img.shields.io/badge/Dart-3.14.3-0B6E4F?logo=dart&logoColor=white)
![Status: em desenvolvimento](https://img.shields.io/badge/status-em%20desenvolvimento-E0A526)

### [▶ Abrir o app no navegador](https://erikmazzuco.github.io/TCC-2027-UTFPR/) &nbsp;·&nbsp; [📱 Baixar para Android](https://github.com/ErikMazzuco/TCC-2027-UTFPR/releases/latest)

Funciona no celular e no computador. Instalado, abre até sem internet.

[Sobre o app](https://erikmazzuco.github.io/TCC-2027-UTFPR/sobre.html) &nbsp;·&nbsp; [Aviso de Privacidade](https://erikmazzuco.github.io/TCC-2027-UTFPR/privacidade.html)

<br>

<img src="docs/capturas/login.png" width="30%" alt="Tela de login com e-mail, senha e opção de criar conta">
&nbsp;
<img src="docs/capturas/trilha.png" width="30%" alt="Trilha ondulada com lições concluídas, a lição atual e as próximas">
&nbsp;
<img src="docs/capturas/licao.png" width="30%" alt="Página de uma lição com texto curto e botão Continuar">

<br><br>

<img src="docs/capturas/perfil.png" width="30%" alt="Perfil com foto, nome e redes sociais">
&nbsp;
<img src="docs/capturas/editar.png" width="30%" alt="Edição de perfil com foto, nome e links">
&nbsp;
<img src="docs/capturas/trofeus.png" width="30%" alt="Aba de troféus com um conquistado e três por vir">

</div>

## Por que este projeto existe

Muita gente começa na academia sem conhecer o básico: como os músculos funcionam, por que o descanso importa, o que significam os termos que os profissionais usam. Essa falta de base pode gerar insegurança e diminuir a motivação para continuar.

Os aplicativos fitness analisados no TCC usam gamificação para **incentivar ou monitorar o exercício**. O FitTrilha usa gamificação para **ensinar os conceitos**, organizados em trilhas de aprendizagem.

## Como a trilha funciona

Uma trilha é uma sequência de módulos. Cada módulo trata de um tema e tem um objetivo de aprendizagem. Este é o ciclo planejado:

```mermaid
flowchart LR
    A[Abrir o módulo] --> B[Estudar o conteúdo]
    B --> C[Responder ao quiz]
    C --> D[Ver a explicação<br>de cada resposta]
    D --> E{Atingiu o<br>mínimo?}
    E -- Sim --> F[Próximo módulo<br>liberado]
    E -- Não --> B
```

> [!NOTE]
> A trilha está completa, com quatro módulos. Cada um tem lições curtas, um desafio e um quiz, e a aprovação no quiz abre o módulo seguinte. A próxima etapa é a avaliação técnica do app.

Três decisões, baseadas na literatura do TCC, guiam o projeto:

- **O foco é o seu progresso.** Competição acentuada pode causar estresse em apps fitness, então a evolução individual vem antes de qualquer ranking.
- **Errar também ensina.** O feedback traz uma explicação curta do conceito, e não só "certo" ou "errado".
- **Ponto precisa ter motivo.** Toda mecânica de jogo deve estar ligada a um objetivo de aprendizagem.

## Roadmap

- [x] Banco de dados local (SQLite com Drift)
- [x] Criar conta, entrar e continuar conectado
- [x] Tela inicial com perfil e trilha
- [x] Módulo 1 com objetivo e cinco lições
- [x] Trilha interativa, com progresso salvo e lições liberadas em ordem
- [x] Perfil com foto e redes sociais
- [x] Aba de troféus
- [x] Conta online (Supabase), com o app ainda funcionando sem internet
- [x] Painel do administrador para acompanhar o progresso dos alunos
- [x] Confirmar o e-mail e recuperar a senha por código
- [x] Entrar com o Google
- [x] Quizzes com feedback explicativo
- [x] Desbloqueio do módulo seguinte pelo desempenho no quiz
- [x] Níveis, pontos e troféus ligados à aprendizagem
- [x] Desafio "Ligue os pares" no módulo 1
- [x] Módulo 2 (Grupos musculares) com o desafio "Mapa do corpo"
- [x] Módulo 3 (Descanso e recuperação) com o desafio "Jogo da memória"
- [x] Módulo 4 (Segurança no exercício) com o desafio "Semáforo da segurança"
- [ ] Avaliação técnica: testes funcionais, inspeção heurística e checklist de requisitos

## Como rodar

Para só usar o app, abra a [versão publicada](https://erikmazzuco.github.io/TCC-2027-UTFPR/), atualizada a cada envio para a `main`. A conta e o progresso ficam no aparelho e, com internet, também na conta online, para continuar em outro aparelho.

Para instalar:

| Onde | Como |
| --- | --- |
| iPhone | Abra o link no Safari ou no Chrome, toque em Compartilhar e em **Adicionar à Tela de Início**. |
| Computador | No Chrome ou no Edge, clique no ícone de instalar na barra de endereço. |
| Android | Baixe o APK da [última release](https://github.com/ErikMazzuco/TCC-2027-UTFPR/releases/latest), ou instale pelo Chrome como no computador. |

Depois do primeiro acesso com internet, o app instalado abre sem internet. Com internet, ele busca sozinho a versão mais nova a cada abertura.

Para rodar o código, você precisa do [Flutter](https://docs.flutter.dev/get-started/install) (versão usada: 3.50.3) e do Google Chrome.

```bash
git clone https://github.com/ErikMazzuco/TCC-2027-UTFPR.git
cd TCC-2027-UTFPR
flutter pub get
.\rodar.bat
```

Para usar a conta online, copie o `.env.exemplo` para `.env` e preencha com o endereço e a chave **publishable** do projeto no Supabase. O `.env` não vai para o Git, e o `rodar.bat` o usa sozinho. Sem ele, o app funciona só com o banco do aparelho. Na publicação, os mesmos valores vêm dos segredos do repositório (`SUPABASE_URL` e `SUPABASE_CHAVE_PUBLICA`).

O esquema do banco online fica em `supabase/migrations/`. O passo a passo do envio de e-mails está em `supabase/configurar_email.md`, e o da entrada com o Google, em `supabase/configurar_google.md`.

<details>
<summary><b>Painel do administrador</b></summary>

<br>

Contas marcadas como administrador veem, no Perfil, o **Painel do administrador**: resumo da turma e progresso de cada aluno (nível, pontos, lições, quiz e troféus), em ordem alfabética e sem ranking. A marca fica no servidor, onde o próprio usuário não consegue alterá-la. Para marcar uma conta, rode no SQL Editor do Supabase, trocando o e-mail:

```sql
update auth.users
set raw_app_meta_data =
  coalesce(raw_app_meta_data, '{}'::jsonb) || '{"papel": "admin"}'::jsonb
where email = 'email-da-conta@exemplo.com';
```

Depois, saia e entre de novo no app com essa conta. Quem protege os dados é a função `painel_alunos()` do banco online: ela recusa qualquer conta sem a marca, e não entrega senha, foto nem redes sociais.

</details>

> [!IMPORTANT]
> No Windows, prefira o `rodar.bat` ao `flutter run -d chrome`. O Flutter abre o Chrome com um perfil temporário, e as contas criadas podem sumir quando o terminal é fechado. O `rodar.bat` guarda tudo na pasta `.perfil-chrome`, que não vai para o Git.

No macOS ou no Linux, use `flutter run -d chrome` e encerre com `q`.

> [!TIP]
> Com o app aberto, aperte `r` no terminal para ver suas mudanças na hora e `q` para sair.

> [!WARNING]
> No Windows, se o `flutter pub get` pedir o "Modo de Desenvolvedor", ative-o nas configurações do sistema ou apenas rode o comando de novo: o aviso não impede o uso no Chrome.

Para rodar os testes:

```bash
flutter test
```

Se você mudar as tabelas do banco, gere o código do Drift de novo:

```bash
dart run build_runner build
```

<details>
<summary><b>Rodar no Android ou no Windows</b></summary>

<br>

O projeto já inclui as duas plataformas, mas até agora só foi testado no Chrome. Cada uma exige uma instalação extra:

| Plataforma | O que instalar |
| --- | --- |
| Android | Android Studio, com o Android SDK |
| Windows | Visual Studio, com "Desenvolvimento para desktop com C++" |

O comando `flutter doctor` mostra o que ainda falta na sua máquina.

</details>

## Arquitetura

O código é separado em camadas, para que telas, regras e dados possam evoluir sem se misturar.

```
lib/
├── main.dart        ponto de entrada
├── app.dart         configuração e nome do app
├── interface/       telas, componentes e tema
│   ├── acesso/      login, Google, criar conta e códigos por e-mail
│   ├── inicio/      trilha de módulos e lições
│   ├── licao/       páginas de cada lição
│   ├── desafio/     desafios: pares, mapa do corpo, memória e semáforo
│   ├── painel/      painel do administrador
│   └── perfil/      perfil, edição e troféus
├── dominio/         modelos e regras de negócio
└── dados/           banco local, conta online, sincronização e conteúdo
supabase/
├── migrations/      tabelas e regras de acesso (RLS) do banco online
└── modelos_email/   mensagens com os códigos
ferramentas/         páginas públicas e service worker do site
```

| Tecnologia | Uso | Situação |
| --- | --- | --- |
| Flutter e Dart | Interface e lógica do app | Em uso |
| SQLite e Drift | Contas, sessão, perfil, troféus e progresso no aparelho | Em uso |
| Supabase (PostgreSQL, Auth e Storage) | Conta online e cópia do perfil e do progresso | Em uso |
| SQLite e Drift | Conteúdo das trilhas | Planejado |

O banco do aparelho é o principal, e o app funciona **sem internet**. Com conexão, o Supabase guarda a conta e sincroniza o perfil e o progresso, para a pessoa continuar em outro aparelho. Ao juntar dois aparelhos, o progresso nunca regride (lições e troféus se somam, e o quiz fica com o melhor resultado), e no perfil vale a edição mais recente.

### Conteúdo das lições

Cada lição mostra a fonte na última tela. Os textos são adaptados de:

| Módulo | Fontes |
| --- | --- |
| 1 · Fundamentos da atividade física | [Guia de Atividade Física para a População Brasileira](https://bvsms.saude.gov.br/bvs/publicacoes/guia_atividade_fisica_populacao_brasileira.pdf) (Ministério da Saúde, 2021) |
| 2 · Grupos musculares | Betts et al., *Anatomy and Physiology 2e* (OpenStax, 2022) |
| 3 · Descanso e recuperação | Betts et al. (2022), Guia (2021), National Heart, Lung, and Blood Institute (NIH, 2022) e Ministério da Saúde (2026) |
| 4 · Segurança no exercício | Guia (2021), MedlinePlus (2025 e 2026), Biblioteca Virtual em Saúde (2013) e Ministério da Saúde (2026) |

### Contas e senhas

- Criar a conta exige internet. Depois, dá para entrar sem internet em qualquer conta que já foi usada naquele aparelho.
- A senha nunca é gravada em texto. Online, quem confere a senha é o Supabase Auth. No aparelho fica só um hash com sal aleatório, para a entrada sem internet: Argon2id no Android e no Windows, PBKDF2-HMAC-SHA256 no navegador.
- No banco online, regras de segurança por linha (RLS) deixam cada pessoa ler e gravar só os próprios dados. A foto fica num armazenamento privado, na pasta da própria pessoa.
- A foto é reduzida e perde os dados ocultos do arquivo, como a localização, antes de ser salva ou enviada.
- Contas criadas antes da conta online passam para ela no primeiro login com internet, levando o progresso.
- Para confirmar o e-mail ou trocar uma senha esquecida, a pessoa digita no app um **código** que chega por e-mail. Um link abriria no navegador, fora do app instalado. O envio depende da configuração descrita em `supabase/configurar_email.md` (issue #47).
- Quem prefere entra com o **Google**, sem criar outra senha: o app abre a página do Google e volta sozinho. Se já existe conta com o mesmo e-mail, a pessoa continua nela, com o progresso. Uma conta criada assim não tem senha no aparelho, então entrar de novo precisa de internet. A configuração está em `supabase/configurar_google.md` (issue #61).
- O [Aviso de Privacidade](https://erikmazzuco.github.io/TCC-2027-UTFPR/privacidade.html) também pode ser lido no site, sem abrir o app. Cada publicação gera a página a partir do mesmo texto que o app mostra (issue #62).
- O banco do aparelho não é criptografado: as contas separam os perfis no app, mas não protegem os dados de quem tem acesso ao aparelho.

## Quem faz

<div align="center">

**Desenvolvimento de uma plataforma educacional gamificada<br>para apoio ao aprendizado de conceitos fitness**

Bacharelado em Ciência da Computação<br>
Universidade Tecnológica Federal do Paraná (UTFPR), Medianeira

<table>
  <tr>
    <td align="center" width="300">
      <a href="https://github.com/ErikMazzuco"><img src="docs/equipe/erik.png" width="140" alt="Foto de Erik Matheus Mazzuco"></a>
      <br><br>
      <b>Erik Matheus Mazzuco</b>
      <br>
      Autor
      <br><br>
      <a href="https://github.com/ErikMazzuco"><img src="https://img.shields.io/badge/ErikMazzuco-14291F?logo=github&logoColor=white" alt="GitHub: ErikMazzuco"></a>
    </td>
    <td align="center" width="300">
      <a href="https://github.com/evertonfoz"><img src="docs/equipe/everton.png" width="140" alt="Foto de Everton Coimbra de Araújo"></a>
      <br><br>
      <b>Prof. Dr. Everton Coimbra de Araújo</b>
      <br>
      Orientador
      <br><br>
      <a href="https://github.com/evertonfoz"><img src="https://img.shields.io/badge/evertonfoz-14291F?logo=github&logoColor=white" alt="GitHub: evertonfoz"></a>
    </td>
  </tr>
</table>

</div>

> [!IMPORTANT]
> O conteúdo do FitTrilha é introdutório e educacional. Ele não prescreve treinos nem dietas e não substitui a orientação de profissionais habilitados.
