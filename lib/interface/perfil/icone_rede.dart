import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../dominio/rede_social.dart';
import '../tema.dart';

class IconeRede extends StatelessWidget {
  const IconeRede(this.rede, {super.key});

  final RedeSocial rede;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: Center(
        child: FaIcon(
          switch (rede) {
            RedeSocial.instagram => FontAwesomeIcons.instagram,
            RedeSocial.strava => FontAwesomeIcons.strava,
            RedeSocial.linkedin => FontAwesomeIcons.linkedin,
            RedeSocial.github => FontAwesomeIcons.github,
            RedeSocial.site => FontAwesomeIcons.globe,
          },
          size: 20,
          color: Cores.verde,
        ),
      ),
    );
  }
}
