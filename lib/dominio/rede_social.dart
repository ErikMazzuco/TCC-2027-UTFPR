/// Redes que a pessoa pode colocar no perfil. O nome de cada valor é gravado
/// no banco, então não renomeie os que já existem.
enum RedeSocial {
  instagram('Instagram', 'instagram.com'),
  strava('Strava', 'strava.com'),
  linkedin('LinkedIn', 'linkedin.com'),
  github('GitHub', 'github.com'),
  site('Site pessoal', null);

  const RedeSocial(this.nome, this.dominio);

  final String nome;

  /// Endereço que o link precisa ter. Nulo quando aceita qualquer site.
  final String? dominio;

  String get exemplo => dominio == null ? 'seusite.com' : '$dominio/seunome';

  /// Devolve o link completo, ou nulo se ele não for desta rede.
  String? normalizar(String texto) {
    final limpo = texto.trim();
    if (limpo.isEmpty || limpo.contains(RegExp(r'\s'))) return null;

    final uri = Uri.tryParse(limpo.contains('://') ? limpo : 'https://$limpo');
    // Só páginas web: barra links como "javascript:" e "file:".
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      return null;
    }

    final endereco = uri.host.toLowerCase();
    final esperado = dominio;
    if (esperado == null) {
      return endereco.contains('.') ? uri.toString() : null;
    }
    final mesmaRede = endereco == esperado || endereco.endsWith('.$esperado');
    final temPerfil = uri.pathSegments.any((parte) => parte.isNotEmpty);
    return mesmaRede && temPerfil ? uri.toString() : null;
  }

  /// Validação de formulário: vazio é permitido, porque a rede é opcional.
  String? validar(String? texto) {
    if ((texto ?? '').trim().isEmpty || normalizar(texto!) != null) return null;
    return 'Cole o link completo, por exemplo: $exemplo';
  }
}
