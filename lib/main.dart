import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final game = SudanGame();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'شوارع السودان',
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: const Color(0xFF1A0F0A),
        body: Stack(
          children: [
            GameWidget(game: game),
            Positioned(
              top: 36,
              left: 8,
              right: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Btn(Icons.skip_previous, () {
                    if (game.levelIdx > 0) game.start(game.levelIdx - 1);
                  }),
                  Row(
                    children: [
                      _Btn(Icons.directions_car, game.nextCar),
                      const SizedBox(width: 8),
                      _Btn(Icons.refresh, () => game.start(game.levelIdx)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final VoidCallback tap;
  const _Btn(this.icon, this.tap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.amber, width: 1.5),
        ),
        child: Icon(icon, color: Colors.amber, size: 22),
      ),
    );
  }
}      }
    });
  }

  void _showWinDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('مبروك! 🎉'),
          content: const Text(
            'أنهيت مهمات بحري التجريبية!',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('متابعة'),
            ),
          ],
        ),
      );
    });
  }

  Widget moveButton(
    IconData icon,
    double dx,
    double dy,
  ) {
    return IconButton.filled(
      onPressed: () => move(dx, dy),
      icon: Icon(icon),
      iconSize: 30,
    );
  }

  @override
  Widget build(BuildContext context) {
    final finished = mission >= missionPoints.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('بحري - المرحلة التجريبية'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.black87,
              padding: const EdgeInsets.all(10),
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    'الشخصية: ${widget.character.name}',
                  ),
                  Text('الفلوس: $money جنيه افتراضي'),
                  Text(
                    finished
                        ? 'أكملت كل المهمات!'
                        : 'المهمة ${mission + 1}: '
                          '${missionNames[mission]}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;

                  return CustomPaint(
                    size: Size(width, height),
                    painter: StreetPainter(
                      playerX: playerX,
                      playerY: playerY,
                      target: finished
                          ? null
                          : missionPoints[mission],
                      character: widget.character,
                      clothing: widget.clothing,
                    ),
                  );
                },
              ),
            ),

            Container(
              color: const Color(0xFF17232E),
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  moveButton(
                    Icons.keyboard_arrow_up,
                    0,
                    -12,
                  ),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      moveButton(
                        Icons.keyboard_arrow_left,
                        -12,
                        0,
                      ),
                      const SizedBox(width: 40),
                      moveButton(
                        Icons.keyboard_arrow_right,
                        12,
                        0,
                      ),
                    ],
                  ),
                  moveButton(
                    Icons.keyboard_arrow_down,
                    0,
                    12,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StreetPainter extends CustomPainter {
  final double playerX;
  final double playerY;
  final Offset? target;
  final GameCharacter character;
  final Color clothing;

  StreetPainter({
    required this.playerX,
    required this.playerY,
    required this.target,
    required this.character,
    required this.clothing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.clipRect(
      Offset.zero & size,
    );

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final groundPaint = Paint()
      ..color = const Color(0xFFD6BC87);

    canvas.drawRect(
      Offset.zero & size,
      groundPaint,
    );

    // World follows the player.
    canvas.translate(
      center.dx - playerX,
      center.dy - playerY,
    );

    final roadPaint = Paint()
      ..color = const Color(0xFF444A50);

    final linePaint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 3;

    // Main roads
    canvas.drawRect(
      const Rect.fromLTWH(-80, -1000, 160, 2000),
      roadPaint,
    );

    canvas.drawRect(
      const Rect.fromLTWH(-1000, -60, 2000, 120),
      roadPaint,
    );

    // Road markings
    for (int y = -1000; y < 1000; y += 65) {
      canvas.drawLine(
        Offset(0, y.toDouble()),
        Offset(0, y + 30.0),
        linePaint,
      );
    }

    for (int x = -1000; x < 1000; x += 65) {
      canvas.drawLine(
        Offset(x.toDouble(), 0),
        Offset(x + 30.0, 0),
        linePaint,
      );
    }

    // Simple buildings
    final buildingPaint = Paint()
      ..color = const Color(0xFFAD7955);

    final roofPaint = Paint()
      ..color = const Color(0xFF844F37);

    for (int row = -3; row <= 3; row++) {
      for (int col = -3; col <= 3; col++) {
        if (row == 0 || col == 0) continue;

        final x = col * 220.0 - 55;
        final y = row * 180.0 - 45;

        canvas.drawRect(
          Rect.fromLTWH(x + 5, y + 5, 100, 80),
          buildingPaint,
        );

        canvas.drawRect(
          Rect.fromLTWH(x, y, 100, 75),
          roofPaint,
        );
      }
    }

    // Mission marker
    if (target != null) {
      canvas.drawCircle(
        target!,
        22,
        Paint()
          ..color = Colors.amber.withValues(alpha: 0.35),
      );

      canvas.drawCircle(
        target!,
        9,
        Paint()..color = Colors.amber,
      );
    }

    // Player shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(playerX, playerY + 8),
        width: 28,
        height: 12,
      ),
      Paint()..color = Colors.black38,
    );

    // Player
    canvas.save();

    canvas.translate(
      playerX - 15,
      playerY - 28,
    );

    canvas.scale(0.65);

    PersonPainter(
      character: character,
      clothing: clothing,
    ).paint(
      canvas,
      const Size(45, 65),
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StreetPainter oldDelegate) {
    return oldDelegate.playerX != playerX ||
        oldDelegate.playerY != playerY ||
        oldDelegate.target != target ||
        oldDelegate.character != character ||
        oldDelegate.clothing != clothing;
  }
}

