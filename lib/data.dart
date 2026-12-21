import 'package:flutter/material.dart';

class Car {
  final String name;
  final double w;
  final double h;
  final double speed;
  final double hp;
  final Color color;
  final Color accent;
  final bool crush;

  const Car(this.name, this.w, this.h, this.speed, this.hp, this.color, this.accent, this.crush);
}

class Level {
  final int num;
  final String city;
  final Color ground;
  final Color sky;
  final double enemySpeed;
  final double traffic;
  final double goal;

  const Level(this.num, this.city, this.ground, this.sky, this.enemySpeed, this.traffic, this.goal);
}

final List<Car> cars = [
  const Car('قلاب', 1.45, 1.35, 0.85, 5, Color(0xFFE65100), Color(0xFFFFB300), true),
  const Car('هوستن', 1.35, 1.55, 0.95, 4, Color(0xFF1E88E5), Color(0xFF80DEEA), true),
  const Car('بابور', 1.40, 1.20, 0.90, 5, Color(0xFF212121), Color(0xFFFFC107), true),
  const Car('هايلوكس', 1.05, 1.15, 1.30, 3, Color(0xFFC62828), Color(0xFFFFFFFF), false),
  const Car('راس', 1.20, 1.25, 1.10, 4, Color(0xFF2E7D32), Color(0xFFFFEB3B), false),
];

final List<Level> levels = List.generate(50, (i) {
  final n = i + 1;
  final cities = ['الخرطوم', 'أم درمان', 'بحري', 'مدني', 'بورتسودان'];
  final grounds = [
    const Color(0xFF8D6E63),
    const Color(0xFF795548),
    const Color(0xFF546E7A),
    const Color(0xFFA1887F),
    const Color(0xFFD84315),
  ];
  final skys = [
    const Color(0xFF2D160D),
    const Color(0xFF3E2723),
    const Color(0xFF0D1B2A),
    const Color(0xFF4E342E),
    const Color(0xFFBF360C),
  ];
  final idx = (i ~/ 10).clamp(0, 4);
  final boss = n % 10 == 0;

  double sp = 1.2 + (n * 0.03);
  double tr = 0.50 + (n * 0.008);
  double gl = 1300 + (n * 80);

  if (n > 10) { sp += 0.3; tr += 0.10; }
  if (n > 25) { sp += 0.5; tr += 0.15; }
  if (n > 40) { sp += 0.8; tr += 0.20; }
  if (boss) { sp += 0.8; gl *= 1.25; }

  return Level(
    n,
    cities[idx],
    grounds[idx],
    skys[idx],
    sp.clamp(1.0, 4.5),
    tr.clamp(0.4, 0.95),
    gl,
  );
});
