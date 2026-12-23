import 'package:material_ui/material_ui.dart';

import '../dominio/desafio.dart';
import '../dominio/jogo_memoria.dart';
import '../dominio/mapa_corpo.dart';
import '../dominio/semaforo_seguranca.dart';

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
  'm3-fadiga' => Icons.battery_2_bar,
  'm3-recuperacao' => Icons.healing,
  'm3-dor' => Icons.sentiment_neutral,
  'm3-sono' => Icons.bedtime,
  'm4-preparo' => Icons.local_fire_department,
  'm4-tecnica' => Icons.sports_gymnastics,
  'm4-ambiente' => Icons.wb_sunny,
  'm4-sinais' => Icons.monitor_heart,
  _ => Icons.menu_book,
};

/// Ícone de cada jogo, usado na trilha e no resultado.
IconData iconeDoDesafio(Desafio desafio) => switch (desafio) {
  DesafioMapa() => Icons.accessibility,
  DesafioMemoria() => Icons.style,
  DesafioSemaforo() => Icons.traffic,
  _ => Icons.extension,
};
