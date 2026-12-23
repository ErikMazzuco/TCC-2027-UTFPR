import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/trilha_inicial.dart';
import 'package:plataforma_fitness/dominio/privacidade.dart';

import '../ferramentas/gerar_paginas_publicas.dart';

void main() {
  group('páginas públicas do site (#62)', () {
    final paginas = montarPaginas(Directory('ferramentas/paginas'));
    final sobre = paginas['sobre.html']!;
    final privacidade = paginas['privacidade.html']!;

    /// O que a pessoa lê, sem as marcas do HTML.
    String lido(String html) => html
        .replaceAll(RegExp('<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#47;', '/')
        .replaceAll('&gt;', '>');

    test('o Aviso de Privacidade sai inteiro, na versão do app', () {
      final texto = lido(privacidade);
      expect(texto, contains(versaoAvisoPrivacidade));
      for (final secao in secoesPrivacidadeLgpd) {
        expect(texto, contains(secao.titulo));
        for (final linha in secao.conteudo.split('\n')) {
          expect(texto, contains(linha.replaceFirst('• ', '')));
        }
      }
    });

    test('a apresentação traz todos os módulos e leva ao Aviso', () {
      final texto = lido(sobre);
      for (final modulo in trilhaInicial) {
        expect(texto, contains(modulo.titulo));
        expect(texto, contains(modulo.objetivo));
        expect(texto, contains('desafio "${modulo.desafio!.titulo}" e quiz'));
      }
      expect(sobre, contains('href="privacidade.html"'));
    });

    test('abrem sem JavaScript e sem baixar nada de outros sites', () {
      for (final html in [sobre, privacidade]) {
        expect(html, isNot(contains('<script')));
        expect(html, isNot(contains('src="http')));
        expect(html, isNot(matches(RegExp('<link[^>]+href="http'))));
      }
      expect(
        paginas['paginas.css'],
        isNot(anyOf(contains('@import'), contains('url('))),
      );
    });

    test('os links internos apontam para arquivos que existem', () {
      final enderecos = RegExp('(?:href|src)="([^"]+)"');
      for (final html in [sobre, privacidade]) {
        for (final link in enderecos.allMatches(html)) {
          final alvo = link[1]!;
          if (alvo.startsWith('https://') || alvo == './') continue;
          expect(
            paginas.containsKey(alvo) || File('web/$alvo').existsSync(),
            isTrue,
            reason: alvo,
          );
        }
      }
    });

    test('a entrada do site leva às páginas e prova que ele é nosso', () {
      final entrada = File('web/index.html').readAsStringSync();
      final semJavaScript = RegExp(
        '<noscript>(.*?)</noscript>',
        dotAll: true,
      ).allMatches(entrada).map((trecho) => trecho[1]).join();
      expect(semJavaScript, contains('width=device-width'));
      expect(semJavaScript, contains('href="sobre.html"'));
      expect(semJavaScript, contains('href="privacidade.html"'));
      expect(
        entrada,
        contains('name="google-site-verification"'),
        reason: 'sem ele, o Google deixa de reconhecer o site como nosso',
      );
    });
  });

  group('conversão dos textos do app', () {
    test('separa parágrafos de listas e destaca o assunto do item', () {
      expect(
        textoEmHtml('Você pode:\n• Nome: exibir\n• Sair da conta.\nFim.'),
        '<p>Você pode:</p>\n'
        '<ul>\n'
        '<li><strong>Nome:</strong> exibir</li>\n'
        '<li>Sair da conta.</li>\n'
        '</ul>\n'
        '<p>Fim.</p>\n',
      );
      expect(textoEmHtml('• Só um item'), endsWith('</ul>\n'));
    });

    test('sinais usados pelo HTML viram texto comum', () {
      expect(
        textoEmHtml('Perfil > Dados & <b>fotos</b>'),
        '<p>Perfil &gt; Dados &amp; &lt;b&gt;fotos&lt;&#47;b&gt;</p>\n',
      );
    });

    test('marcador sem valor, ou valor sem marcador, interrompe', () {
      expect(preencher('Olá, __NOME__!', {'NOME': 'Ana'}), 'Olá, Ana!');
      expect(() => preencher('__NOME__', {}), throwsFormatException);
      expect(() => preencher('Olá!', {'NOME': 'Ana'}), throwsFormatException);
    });
  });
}
