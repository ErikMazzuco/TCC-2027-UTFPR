import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../dominio/rede_social.dart';
import '../tema.dart';

class IconeRede extends StatelessWidget {
  const IconeRede(this.rede, {super.key, this.cor, this.tamanho = 20});

  final RedeSocial rede;

  /// Sem cor, usa o verde de destaque do tema atual.
  final Color? cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: tamanho + 4,
      child: Center(
        child: FaIcon(
          switch (rede) {
            RedeSocial.instagram => FontAwesomeIcons.instagram,
            RedeSocial.strava => FontAwesomeIcons.strava,
            RedeSocial.linkedin => FontAwesomeIcons.linkedin,
            RedeSocial.github => FontAwesomeIcons.github,
            RedeSocial.site => FontAwesomeIcons.globe,
          },
          size: tamanho,
          color: cor ?? context.cores.destaque,
        ),
      ),
    );
  }
}
