/// Gera as páginas públicas do site já compilado (#62): a apresentação do app
/// (`sobre.html`) e o Aviso de Privacidade (`privacidade.html`).
///
/// O app desenha os textos na tela como imagem, então buscadores e a revisão do
/// Google não encontram nada para ler nele. Estas páginas são HTML comum, sem
/// JavaScript, e abrem sem conta.
///
/// Uso, depois de `flutter build web` e antes do service worker, que guarda as
/// páginas para abrirem sem internet:
///
/// ```
/// dart run ferramentas/gerar_paginas_publicas.dart build/web
/// ```
///
/// Os modelos ficam em `ferramentas/paginas/`. O Aviso e os módulos saem do
/// código do app, para o site nunca dizer algo diferente dele.
library;

import 'dart:convert';
import 'dart:io';

import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/modulo.dart';
import 'package:plataforma_fitness/dominio/privacidade.dart';

const _html = HtmlEscape();

/// Troca cada `__MARCADOR__` do [modelo] pelo valor de mesmo nome.
///
/// Marcador sem valor, ou valor sem marcador, é erro do modelo: a publicação
/// para, em vez de sair com a página pela metade.
String preencher(String modelo, Map<String, String> valores) {
  final usados = <String>{};
  final pagina = modelo.replaceAllMapped(RegExp('__([A-Z]+)__'), (marcador) {
    final nome = marcador[1]!;
    final valor = valores[nome];
    if (valor == null) {
      throw FormatException('O modelo pede __${nome}__, que não tem valor.');
    }
    usados.add(nome);
    return valor;
  });
  final sobraram = valores.keys.toSet().difference(usados);
  if (sobraram.isNotEmpty) {
    throw FormatException('O modelo não usa: ${sobraram.join(', ')}.');
  }
  return pagina;
}

/// Converte um texto do app: linhas com "•" viram lista, e as outras,
/// parágrafos.
String textoEmHtml(String texto) {
  final html = StringBuffer();
  var emLista = false;
  for (final linha in texto.split('\n')) {
    final ehItem = linha.startsWith('• ');
    if (ehItem != emLista) html.writeln(ehItem ? '<ul>' : '</ul>');
    emLista = ehItem;
    html.writeln(
      ehItem
          ? '<li>${_itemEmHtml(linha.substring(2))}</li>'
          : '<p>${_html.convert(linha)}</p>',
    );
  }
  if (emLista) html.writeln('</ul>');
  return html.toString();
}

/// Destaca o assunto do item, como em "Nome: exibir sua saudação".
String _itemEmHtml(String item) {
  final assunto = RegExp(r'^[^:;.]+:(?= )').stringMatch(item);
  if (assunto == null) return _html.convert(item);
  return '<strong>${_html.convert(assunto)}</strong>'
      '${_html.convert(item.substring(assunto.length))}';
}

String secoesEmHtml(List<SecaoPrivacidade> secoes) => [
  for (final secao in secoes)
    '<section>\n<h2>${_html.convert(secao.titulo)}</h2>\n'
        '${textoEmHtml(secao.conteudo)}</section>',
].join('\n');

String modulosEmHtml(List<Modulo> modulos) => [
  for (final modulo in modulos)
    if (modulo.disponivel)
      '<li>\n<h3>${_html.convert(modulo.titulo)}</h3>\n'
          '<p>${_html.convert(modulo.objetivo)}</p>\n'
          '<p class="partes">${_html.convert(_partes(modulo))}</p>\n</li>',
].join('\n');

/// Como em '5 lições, desafio "Ligue os pares" e quiz'.
String _partes(Modulo modulo) {
  final partes = [
    '${modulo.licoes.length} lições',
    if (modulo.desafio case final desafio?) 'desafio "${desafio.titulo}"',
    if (modulo.quiz != null) 'quiz',
  ];
  if (partes.length == 1) return partes.single;
  return '${partes.take(partes.length - 1).join(', ')} e ${partes.last}';
}

/// Monta os arquivos do site a partir dos [modelos]: nome e conteúdo.
Map<String, String> montarPaginas(Directory modelos) {
  String ler(String nome) => File('${modelos.path}/$nome').readAsStringSync();

  final moldura = ler('moldura.html');
  String pagina({
    required String titulo,
    required String descricao,
    required String conteudo,
  }) => preencher(moldura, {
    'TITULO': _html.convert(titulo),
    'DESCRICAO': _html.convert(descricao),
    'CONTEUDO': conteudo,
  });

  return {
    'paginas.css': ler('paginas.css'),
    'sobre.html': pagina(
      titulo: 'Sobre o FitTrilha',
      descricao:
          'Aplicativo gratuito que ensina conceitos básicos de atividade '
          'física e exercício com lições curtas, jogos e quizzes.',
      conteudo: preencher(ler('sobre.html'), {
        'MODULOS': modulosEmHtml(trilhaInicial),
      }),
    ),
    'privacidade.html': pagina(
      titulo: 'Aviso de Privacidade do FitTrilha',
      descricao:
          'Quais dados o FitTrilha guarda, para que servem, onde ficam e como '
          'exportá-los ou excluí-los.',
      conteudo: preencher(ler('privacidade.html'), {
        'VERSAO': _html.convert(versaoAvisoPrivacidade),
        'SECOES': secoesEmHtml(secoesPrivacidadeLgpd),
      }),
    ),
  };
}

void main(List<String> argumentos) {
  final site = Directory(argumentos.isEmpty ? 'build/web' : argumentos.first);
  if (!site.existsSync()) {
    stderr.writeln('Pasta do site não encontrada: ${site.path}');
    exit(1);
  }

  final modelos = Directory(
    '${File.fromUri(Platform.script).parent.path}/paginas',
  );
  final paginas = montarPaginas(modelos);
  for (final MapEntry(key: nome, value: conteudo) in paginas.entries) {
    File('${site.path}/$nome').writeAsStringSync(conteudo);
  }
  stdout.writeln('Páginas públicas geradas: ${paginas.keys.join(', ')}.');
}
