import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dominio/rede_social.dart';

void main() {
  test('completa o https e aceita www e subdomínio', () {
    expect(
      RedeSocial.instagram.normalizar(' instagram.com/ana '),
      'https://instagram.com/ana',
    );
    expect(
      RedeSocial.linkedin.normalizar('https://www.linkedin.com/in/ana'),
      'https://www.linkedin.com/in/ana',
    );
    expect(RedeSocial.linkedin.normalizar('br.linkedin.com/in/ana'), isNotNull);
    expect(RedeSocial.site.normalizar('ana.dev'), 'https://ana.dev');
  });

  test('recusa link de outra rede, sem perfil ou que não é página web', () {
    for (final link in [
      'github.com/ana',
      'instagram.com',
      'instagram.com/',
      'falsoinstagram.com/ana',
      'instagram.com.golpe.com/ana',
      'ana',
      'minha página',
      'javascript://instagram.com/ana',
    ]) {
      expect(RedeSocial.instagram.normalizar(link), isNull, reason: link);
    }
    expect(RedeSocial.site.normalizar('file:///c:/segredo.txt'), isNull);
  });

  test('campo vazio é permitido', () {
    expect(RedeSocial.github.validar('  '), isNull);
    expect(RedeSocial.github.validar('ana'), contains('github.com/seunome'));
  });
}
