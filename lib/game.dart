import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import 'data.dart';

class Enemy {
  double x;
  double z;
  bool heavy;
  Enemy(this.x, this.z, this.heavy);
}

class Coin {
  double x;
  double z;
  Coin(this.x, this.z);
}

class SudanGame extends FlameGame with PanDetector, TapCallbacks {
  int levelIdx = 0;
  int carIdx = 0;
  double px = 0;
  double worldZ = 0;
  double hp = 5;
  int coins = 0;
  double shake = 0;
  bool dead = false;
  bool win = false;
  double spawnT = 0;
  double dustT = 0;
  final rnd = Random();
  final List<Enemy> enemies = [];
  final List<Coin> pickups = [];

  Level get lvl => levels[levelIdx];
  Car get car => cars[carIdx];

  @override
  void onLoad() => start(0);

  void start(int i) {
    levelIdx = i.clamp(0, levels.length - 1);
    px = 0;
    worldZ = 0;
    hp = car.hp;
    coins = 0;
    dead = false;
    win = false;
    spawnT = 0;
    enemies.clear();
    pickups.clear();
  }

  void nextCar() {
    carIdx = (carIdx + 1) % cars.length;
    start(levelIdx);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (dead || win) return;

    shake = (shake - dt).clamp(0, 10);
    dustT += dt;
    worldZ += (500 * lvl.enemySpeed * 0.4) * dt * car.speed;

    spawnT += dt;
    if (spawnT > (0.55 / lvl.traffic)) {
      spawnT = 0;
      final lane = rnd.nextInt(3);
      final lx = (lane - 1) * 0.62;
      if (rnd.nextDouble() < 0.72) {
        enemies.add(Enemy(lx, 1800, rnd.nextDouble() < 0.45));
      } else {
        pickups.add(Coin(lx, 1800));
      }
    }

    final move = (500 * lvl.enemySpeed * 0.55) * dt;
    for (final e in enemies) {
      e.z -= move;
    }
    for (final c in pickups) {
      c.z -= move;
    }

    _collide();

    enemies.removeWhere((e) => e.z < -50);
    pickups.removeWhere((c) => c.z < -50);

    if (worldZ >= lvl.goal) win = true;
  }

  void _collide() {
    final pw = 0.24 * car.w;
    for (final e in enemies) {
      final ew = e.heavy ? 0.28 : 0.20;
      if (e.z.abs() < 120 && (e.x - px).abs() < (pw + ew) / 2) {
        if (car.crush && !e.heavy) {
          coins += 5;
          e.z = -999;
          shake = 0.25;
          continue;
        }
        hp -= 1;
        shake = 0.5;
        e.z = -999;
        if (hp <= 0) dead = true;
        break;
      }
    }

    for (final c in pickups) {
      if (c.z.abs() < 90 && (c.x - px).abs() < 0.28) {
        coins += 15;
        c.z = -999;
      }
    }
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (dead || win) return;
    px = (px + info.delta.global.x / size.x * 2.0).clamp(-0.95, 0.95);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (dead) start(levelIdx);
    if (win) {
      if (levelIdx < levels.length - 1) {
        start(levelIdx + 1);
      } else {
        start(0);
      }
    }
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void render(Canvas c) {
    super.render(c);
    final w = size.x;
    final h = size.y;
    final hz = h * 0.30;

    c.drawRect(Rect.fromLTWH(0, 0, w, hz), Paint()..color = lvl.sky);
    c.drawCircle(Offset(w * 0.75, hz * 0.65), w * 0.11, Paint()..color = const Color(0xFFFF6F00));
    c.drawRect(Rect.fromLTWH(0, hz, w, h - hz), Paint()..color = lvl.ground);

    final tl = Offset(w * 0.40, hz);
    final tr = Offset(w * 0.60, hz);
    final bl = Offset(w * 0.02, h);
    final br = Offset(w * 0.98, h);

    final path = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx, br.dy)
      ..lineTo(bl.dx, bl.dy)
      ..close();
    c.drawPath(path, Paint()..color = const Color(0xFF2E2E2E));

    final lp = Paint()..color = const Color(0xFFFFEB3B);
    final off = (worldZ / 40) % 1.0;
    for (int i = 0; i < 12; i++) {
      final t = (i + off) / 12;
      if (t < 0.05 || t > 0.98) continue;
      final y = hz + (h - hz) * (t * t);
      final lx = _lerp(tl.dx, bl.dx, t);
      final rx = _lerp(tr.dx, br.dx, t);
      final cx = (lx + rx) / 2;
      final lw = 2 + 10 * t;

      c.drawLine(Offset(cx, y), Offset(cx, y + lw * 2.5), lp..strokeWidth = lw);

      final edge = Paint()
        ..color = i.isEven ? Colors.white : const Color(0xFFD32F2F)
        ..strokeWidth = lw;
      c.drawLine(Offset(lx, y), Offset(lx, y + lw * 2), edge);
      c.drawLine(Offset(rx, y), Offset(rx, y + lw * 2), edge);
    }

    final objs = [
      ...enemies.map((e) => (e.z, e)),
      ...pickups.map((p) => (p.z, p)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    for (final o in objs) {
      final z = o.$1;
      final t = 1.0 - (z.clamp(0.0, 1800.0) / 1800.0);
      if (t < 0.1) continue;

      if (o.$2 is Enemy) {
        final e = o.$2 as Enemy;
        final y = hz + (h * 0.94 - hz) * (t * t);
        final x = w / 2 + (e.x * w * 0.42 * (0.2 + t * 0.85));
        final cw = w * 0.20 * (e.heavy ? 1.35 : 1.0) * (0.2 + t * 0.85);
        final ch = cw * 1.35;

        c.drawOval(Rect.fromCenter(center: Offset(x, y + ch * 0.4), width: cw * 1.2, height: ch * 0.25), Paint()..color = Colors.black54);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: cw, height: ch), Radius.circular(cw * 0.15)), Paint()..color = e.heavy ? const Color(0xFFB71C1C) : const Color(0xFF455A64));
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y - ch * 0.15), width: cw * 0.75, height: ch * 0.3), Radius.circular(cw * 0.1)), Paint()..color = const Color(0xFF90A4AE));
        c.drawRect(Rect.fromCenter(center: Offset(x, y + ch * 0.15), width: cw * 0.55, height: ch * 0.15), Paint()..color = Colors.black);
        c.drawCircle(Offset(x - cw * 0.3, y + ch * 0.15), cw * 0.06, Paint()..color = Colors.yellow);
        c.drawCircle(Offset(x + cw * 0.3, y + ch * 0.15), cw * 0.06, Paint()..color = Colors.yellow);
      } else {
        final p = o.$2 as Coin;
        final y = hz + (h * 0.90 - hz) * (t * t);
        final x = w / 2 + (p.x * w * 0.42 * (0.2 + t * 0.85));
        final r = w * 0.08 * (0.3 + t * 0.7);
        c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFFFFD54F));
        c.drawCircle(Offset(x - r * 0.3, y - r * 0.3), r * 0.35, Paint()..color = const Color(0xFFFFF59D));
      }
    }

    _drawPlayer(c, w, h);
    _drawHud(c, w, h);

    if (shake > 0) {
      c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.red.withOpacity(shake * 0.3));
    }
  }

  void _drawPlayer(Canvas c, double w, double h) {
    final x = w / 2 + px * w * 0.40;
    final y = h * 0.80;
    final vw = w * 0.25 * car.w;
    final vh = vw * car.h * 1.15;

    c.drawOval(Rect.fromCenter(center: Offset(x, y + vh * 0.4), width: vw * 1.3, height: vh * 0.28), Paint()..color = Colors.black54);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: vw, height: vh), Radius.circular(vw * 0.14)), Paint()..color = car.color);
    c.drawRect(Rect.fromCenter(center: Offset(x, y - vh * 0.20), width: vw * 0.85, height: vh * 0.10), Paint()..color = car.accent);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y - vh * 0.28), width: vw * 0.68, height: vh * 0.18), Radius.circular(vw * 0.08)), Paint()..color = const Color(0xFF1C1C1C));
    c.drawRect(Rect.fromCenter(center: Offset(x, y + vh * 0.30), width: vw * 0.78, height: vh * 0.12), Paint()..color = Colors.black);
    c.drawCircle(Offset(x - vw * 0.35, y + vh * 0.25), vw * 0.07, Paint()..color = car.accent);
    c.drawCircle(Offset(x + vw * 0.35, y + vh * 0.25), vw * 0.07, Paint()..color = car.accent);

    final wp = Paint()..color = const Color(0xFF0D0D0D);
    final ww = vw * 0.18;
    final wh = vh * 0.35;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x - vw * 0.48, y + vh * 0.25), width: ww, height: wh), Radius.circular(ww * 0.3)), wp);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x + vw * 0.48, y + vh * 0.25), width: ww, height: wh), Radius.circular(ww * 0.3)), wp);
  }

  void _drawHud(Canvas c, double w, double h) {
    final tp = TextPaint(style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, backgroundColor: Colors.black54));
    final prog = (worldZ / lvl.goal).clamp(0.0, 1.0);

    tp.render(c, 'مرحلة ${lvl.num}/50 - ${lvl.city}', Vector2(10, 10));
    tp.render(c, 'العربة: ${car.name}', Vector2(10, 34));
    tp.render(c, 'عملات: $coins | صحة: ${hp.toInt()}', Vector2(10, 58));
    tp.render(c, 'التقدم: ${(prog * 100).toInt()}%', Vector2(10, 82));

    if (win) {
      final big = TextPaint(style: const TextStyle(color: Colors.greenAccent, fontSize: 30, fontWeight: FontWeight.bold, backgroundColor: Colors.black87));
      big.render(c, 'فزت!', Vector2(w / 2 - 35, h / 2 - 30));
      big.render(c, 'اضغط للتالي', Vector2(w / 2 - 70, h / 2 + 20));
    }
    if (dead) {
      final big = TextPaint(style: const TextStyle(color: Colors.redAccent, fontSize: 30, fontWeight: FontWeight.bold, backgroundColor: Colors.black87));
      big.render(c, 'تحطمت!', Vector2(w / 2 - 50, h / 2 - 30));
      big.render(c, 'اضغط للإعادة', Vector2(w / 2 - 75, h / 2 + 20));
    }
  }
}
