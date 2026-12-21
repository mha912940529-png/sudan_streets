import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const SudanStreetsApp());
}

class GameCharacter {
  final String name;
  final bool female;
  final Color skin;
  final Color hair;

  const GameCharacter({
    required this.name,
    required this.female,
    required this.skin,
    required this.hair,
  });
}

const characters = <GameCharacter>[
  GameCharacter(
    name: 'أحمد',
    female: false,
    skin: Color(0xFF8D5524),
    hair: Colors.black,
  ),
  GameCharacter(
    name: 'محمد',
    female: false,
    skin: Color(0xFFC68642),
    hair: Colors.black,
  ),
  GameCharacter(
    name: 'عمر',
    female: false,
    skin: Color(0xFF6B3E26),
    hair: Color(0xFF38251B),
  ),
  GameCharacter(
    name: 'مصعب',
    female: false,
    skin: Color(0xFFD5A06A),
    hair: Colors.black,
  ),
  GameCharacter(
    name: 'سارة',
    female: true,
    skin: Color(0xFFB87945),
    hair: Colors.black,
  ),
  GameCharacter(
    name: 'آمنة',
    female: true,
    skin: Color(0xFF8D5524),
    hair: Color(0xFF38251B),
  ),
  GameCharacter(
    name: 'ندى',
    female: true,
    skin: Color(0xFFD5A06A),
    hair: Colors.black,
  ),
  GameCharacter(
    name: 'تسنيم',
    female: true,
    skin: Color(0xFFC68642),
    hair: Color(0xFF38251B),
  ),
];

const clothingColors = <Color>[
  Colors.blue,
  Colors.red,
  Colors.green,
  Colors.purple,
  Colors.orange,
  Colors.white,
];

class SudanStreetsApp extends StatelessWidget {
  const SudanStreetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شوارع السودان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.amber,
        useMaterial3: true,
      ),
      home: const CharacterSelectionScreen(),
    );
  }
}

class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({super.key});

  @override
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState
    extends State<CharacterSelectionScreen> {
  int selectedCharacter = 0;
  int selectedClothing = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('شوارع السودان 🇸🇩'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            const Text(
              'اختار شخصيتك',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: characters.length,
                itemBuilder: (context, index) {
                  final character = characters[index];
                  final selected = selectedCharacter == index;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCharacter = index;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.amber.withValues(alpha: 0.2)
                            : Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? Colors.amber
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(45, 65),
                            painter: PersonPainter(
                              character: character,
                              clothing:
                                  clothingColors[selectedClothing],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            character.name,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const Text(
              'لون الملابس',
              style: TextStyle(fontSize: 18),
            ),

            Wrap(
              spacing: 10,
              children: List.generate(
                clothingColors.length,
                (index) => GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedClothing = index;
                    });
                  },
                  child: CircleAvatar(
                    radius: selectedClothing == index ? 19 : 15,
                    backgroundColor: clothingColors[index],
                    child: selectedClothing == index
                        ? const Icon(
                            Icons.check,
                            color: Colors.black,
                            size: 19,
                          )
                        : null,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          character:
                              characters[selectedCharacter],
                          clothing:
                              clothingColors[selectedClothing],
                        ),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'ابدأ المغامرة',
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PersonPainter extends CustomPainter {
  final GameCharacter character;
  final Color clothing;

  PersonPainter({
    required this.character,
    required this.clothing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(
      size.width / 45,
      size.height / 65,
    );

    final skinPaint = Paint()..color = character.skin;
    final hairPaint = Paint()..color = character.hair;
    final shirtPaint = Paint()..color = clothing;
    final pantsPaint = Paint()
      ..color = const Color(0xFF263849);

    // Legs
    canvas.drawRect(
      const Rect.fromLTWH(13, 43, 8, 18),
      pantsPaint,
    );

    canvas.drawRect(
      const Rect.fromLTWH(25, 43, 8, 18),
      pantsPaint,
    );

    // Arms
    canvas.drawRect(
      const Rect.fromLTWH(5, 25, 8, 22),
      skinPaint,
    );

    canvas.drawRect(
      const Rect.fromLTWH(33, 25, 8, 22),
      skinPaint,
    );

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 23, 22, 24),
        const Radius.circular(5),
      ),
      shirtPaint,
    );

    // Hair
    canvas.drawOval(
      const Rect.fromLTWH(12, 2, 22, 23),
      hairPaint,
    );

    // Face
    canvas.drawOval(
      const Rect.fromLTWH(14, 8, 18, 19),
      skinPaint,
    );

    // Eyes
    final eyePaint = Paint()..color = Colors.black;

    canvas.drawCircle(
      const Offset(19, 16),
      1.2,
      eyePaint,
    );

    canvas.drawCircle(
      const Offset(27, 16),
      1.2,
      eyePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PersonPainter oldDelegate) {
    return oldDelegate.character != character ||
        oldDelegate.clothing != clothing;
  }
}

class GameScreen extends StatefulWidget {
  final GameCharacter character;
  final Color clothing;

  const GameScreen({
    super.key,
    required this.character,
    required this.clothing,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double playerX = 0;
  double playerY = 0;

  int mission = 0;
  int money = 0;

  final List<Offset> missionPoints = [
    const Offset(120, 100),
    const Offset(-130, 160),
    const Offset(150, -150),
  ];

  final List<String> missionNames = [
    'امشي لموقف الركشات',
    'وصل إلى السوق',
    'ارجع إلى نقطة اللقاء',
  ];

  void move(double dx, double dy) {
    if (mission >= missionPoints.length) return;

    setState(() {
      playerX = (playerX + dx).clamp(-200.0, 200.0);
      playerY = (playerY + dy).clamp(-200.0, 200.0);

      final target = missionPoints[mission];

      final distance = math.sqrt(
        math.pow(playerX - target.dx, 2) +
            math.pow(playerY - target.dy, 2),
      );

      if (distance < 24) {
        mission++;
        money += 100;

        if (mission == missionPoints.length) {
          _showWinDialog();
        }
      }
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

