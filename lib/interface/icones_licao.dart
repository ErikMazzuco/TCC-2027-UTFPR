import 'package:material_ui/material_ui.dart';

/// Ícone de cada lição, usado na trilha e dentro dela.
IconData iconeDaLicao(String id) => switch (id) {
  'm1-atividade-fisica' => Icons.directions_walk,
  'm1-dominios' => Icons.place,
  'm1-intensidade' => Icons.speed,
  'm1-exercicio-fisico' => Icons.fitness_center,
  'm1-capacidades' => Icons.accessibility_new,
  'm2-tipos-de-musculo' => Icons.category,
  'm2-como-movem' => Icons.sync_alt,
  'm2-tronco' => Icons.airline_seat_recline_normal,
  'm2-membros' => Icons.directions_run,
  _ => Icons.menu_book,
};
