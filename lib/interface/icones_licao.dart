import 'package:material_ui/material_ui.dart';

/// Ícone de cada lição, usado na trilha e dentro dela.
IconData iconeDaLicao(String id) => switch (id) {
  'm1-atividade-fisica' => Icons.directions_walk,
  'm1-dominios' => Icons.place,
  'm1-intensidade' => Icons.speed,
  'm1-exercicio-fisico' => Icons.fitness_center,
  'm1-capacidades' => Icons.accessibility_new,
  _ => Icons.menu_book,
};
