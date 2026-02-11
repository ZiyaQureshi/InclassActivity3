import "dart:math";
import "dart:ui" as ui;
import "package:flutter/material.dart";

void main() => runApp(const ValentineApp());

class ValentineApp extends StatelessWidget {
  const ValentineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Cupid's Canvas",
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF4F8B),
          brightness: Brightness.dark,
        ),
      ),
      home: const ValentineHome(),
    );
  }
}

enum HeartType { sweet, party, lovestruck }

class HeartStamp {
  HeartStamp({
    required this.position,
    required this.type,
    required this.size,
    required this.rotation,
    required this.seed,
  });

  final Offset position;
  final HeartType type;
  final double size;
  final double rotation;
  final int seed;
}

class ValentineHome extends StatefulWidget {
  const ValentineHome({super.key});

  @override
  State<ValentineHome> createState() => _ValentineHomeState();
}

class _ValentineHomeState extends State<ValentineHome>
    with SingleTickerProviderStateMixin {
  final List<HeartStamp> stamps = [];

  HeartType selected = HeartType.party;

  late final AnimationController pulse;
  late final Animation<double> floatAnimation;

  bool pulseOn = true;
  double pulseAmount = 0.12;
  bool showBalloons = false;

  int seedCounter = 1;
  Size lastCanvasSize = const Size(300, 300);

  @override
  void initState() {
    super.initState();
    pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    floatAnimation = Tween<double>(begin: -12, end: 12).animate(
      CurvedAnimation(parent: pulse, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  void addStamp(Offset localPosition) {
    final rnd = Random(seedCounter * 9973 + localPosition.dx.toInt() * 17);
    final size = 70 + rnd.nextInt(40);
    final rotation = (rnd.nextDouble() - 0.5) * 0.6;

    stamps.add(
      HeartStamp(
        position: localPosition,
        type: selected,
        size: size.toDouble(),
        rotation: rotation,
        seed: seedCounter,
      ),
    );

    seedCounter += 1;

    if (stamps.length > 220) {
      stamps.removeAt(0);
    }

    setState(() {});
  }

  void addStampWhileDragging(Offset localPosition) {
    if (stamps.isNotEmpty) {
      final last = stamps.last.position;
      if ((localPosition - last).distance < 18) return;
    }
    addStamp(localPosition);
  }

  String labelFor(HeartType type) {
    switch (type) {
      case HeartType.sweet:
        return "Sweet";
      case HeartType.party:
        return "Party";
      case HeartType.lovestruck:
        return "Lovestruck";
    }
  }

  String emojiFor(HeartType type) {
    switch (type) {
      case HeartType.sweet:
        return "💕";
      case HeartType.party:
        return "🎉";
      case HeartType.lovestruck:
        return "💖";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF000000),
              Color(0xFF1a0a0f),
              Color(0xFF2d1520),
              Color(0xFF4a1f35),
              Color(0xFF662947),
              Color(0xFFFF4F8B),
            ],
            stops: [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildCanvas(),
              const SizedBox(height: 16),
              _buildControlsPanel(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF4F8B), Color(0xFFFF80AB)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF4F8B).withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.favorite,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Cupid's Canvas",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  "Paint your love story",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFFF80AB),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: IconButton(
              onPressed: () => setState(() => stamps.clear()),
              icon: const Icon(Icons.delete_outline),
              tooltip: "Clear Canvas",
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCanvas() {
    return Expanded(
      flex: 7,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4F8B).withOpacity(0.3),
              blurRadius: 40,
              spreadRadius: 10,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: LayoutBuilder(
            builder: (context, constraints) {
              lastCanvasSize = Size(constraints.maxWidth, constraints.maxHeight);
              return GestureDetector(
                onTapDown: (d) => addStamp(d.localPosition),
                onPanStart: (d) => addStamp(d.localPosition),
                onPanUpdate: (d) => addStampWhileDragging(d.localPosition),
                child: CustomPaint(
                  painter: HeartCanvasPainter(
                    stamps: stamps,
                    selected: selected,
                    pulse: pulse,
                    pulseOn: pulseOn,
                    pulseAmount: pulseAmount,
                    showBalloons: showBalloons,
                    floatAnimation: floatAnimation,
                  ),
                  child: const SizedBox.expand(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildControlsPanel() {
    return Expanded(
      flex: 3,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
            ),
          ],
        ),
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildEmojiSelector(),
                const SizedBox(height: 16),
                _buildPulseControl(),
                const SizedBox(height: 16),
                _buildBalloonControl(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmojiSelector() {
    return Row(
      children: HeartType.values.map((type) {
        final isSelected = selected == type;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => selected = type),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Color(0xFFFF4F8B), Color(0xFFFF80AB)],
                      )
                    : null,
                color: isSelected ? null : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFFF4F8B)
                      : Colors.white.withOpacity(0.1),
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFF4F8B).withOpacity(0.5),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    emojiFor(type),
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labelFor(type),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPulseControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.favorite, color: Color(0xFFFF80AB), size: 18),
            const SizedBox(width: 8),
            const Text(
              "Pulse",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: pulseOn,
                onChanged: (v) => setState(() => pulseOn = v),
                activeColor: const Color(0xFFFF4F8B),
                activeTrackColor: const Color(0xFFFF80AB),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (pulseOn)
          _buildIOSStyleSlider(
            value: pulseAmount,
            onChanged: (v) => setState(() => pulseAmount = v),
          ),
      ],
    );
  }

  Widget _buildBalloonControl() {
    return Row(
      children: [
        const Icon(Icons.celebration, color: Color(0xFFFF80AB), size: 18),
        const SizedBox(width: 8),
        const Text(
          "Balloons",
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Transform.scale(
          scale: 0.85,
          child: Switch(
            value: showBalloons,
            onChanged: (v) => setState(() => showBalloons = v),
            activeColor: const Color(0xFFFF4F8B),
            activeTrackColor: const Color(0xFFFF80AB),
          ),
        ),
      ],
    );
  }

  Widget _buildIOSStyleSlider({
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;

        void setFromDx(double dx) {
          final clamped = dx.clamp(0.0, trackWidth);
          onChanged((clamped / trackWidth).clamp(0.0, 1.0));
        }

        return GestureDetector(
          onTapDown: (d) => setFromDx(d.localPosition.dx),
          onHorizontalDragStart: (d) => setFromDx(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => setFromDx(d.localPosition.dx),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFF4F8B).withOpacity(0.6),
                          const Color(0xFFFF80AB).withOpacity(0.8),
                          const Color(0xFFFF4F8B).withOpacity(0.9),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF4F8B).withOpacity(0.5),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    "${(value * 100).toInt()}%",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HeartCanvasPainter extends CustomPainter {
  HeartCanvasPainter({
    required this.stamps,
    required this.selected,
    required this.pulse,
    required this.pulseOn,
    required this.pulseAmount,
    required this.showBalloons,
    required this.floatAnimation,
  }) : super(repaint: Listenable.merge([pulse, floatAnimation]));

  final List<HeartStamp> stamps;
  final HeartType selected;
  final Animation<double> pulse;
  final bool pulseOn;
  final double pulseAmount;
  final bool showBalloons;
  final Animation<double> floatAnimation;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackground(canvas, size);

    for (final s in stamps) {
      _drawHeartEmoji(
        canvas: canvas,
        center: s.position,
        sizePx: s.size,
        type: s.type,
        rotation: s.rotation,
        seed: s.seed,
        alpha: 1.0,
        outlineOnly: false,
      );
    }

    final center =
        Offset(size.width / 2, size.height / 2 + floatAnimation.value);
    final p = pulseOn ? (1.0 + pulse.value * pulseAmount) : 1.0;

    _drawGlow(canvas, center, 180 * p);

    _drawHeartEmoji(
      canvas: canvas,
      center: center,
      sizePx: 175 * p,
      type: selected,
      rotation: 0.0,
      seed: 4242,
      alpha: 0.18,
      outlineOnly: true,
    );

    _drawHeartEmoji(
      canvas: canvas,
      center: center,
      sizePx: 155 * p,
      type: selected,
      rotation: 0.0,
      seed: 4242,
      alpha: 1.0,
      outlineOnly: false,
    );

    if (showBalloons) {
      _drawBalloons(canvas, center);
    }
  }

  void _drawGlow(Canvas canvas, Offset center, double size) {
    final glowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30)
      ..color = const Color(0xFFFF4F8B).withOpacity(0.6);

    canvas.drawCircle(center, size / 2, glowPaint);
  }

  void _drawBalloons(Canvas canvas, Offset center) {
    final balloonColors = [
      const Color(0xFFFF5252),
      const Color(0xFFFF80AB),
      const Color(0xFFB388FF),
      const Color(0xFF42A5F5),
      const Color(0xFFFFD54F),
    ];

    for (int i = 0; i < 5; i++) {
      final x = center.dx - 120 + i * 60;
      final y = center.dy - 180 - (i % 2) * 20 + floatAnimation.value * 0.5;

      final balloonPaint = Paint()
        ..color = balloonColors[i]
        ..style = PaintingStyle.fill;

      final balloonRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y),
          width: 32,
          height: 40,
        ),
        const Radius.circular(16),
      );
      canvas.drawRRect(balloonRect, balloonPaint);

      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(0.5)
        ..style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x - 6, y - 10), width: 10, height: 14),
        highlightPaint,
      );

      final stringPaint = Paint()
        ..color = balloonColors[i].withOpacity(0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final stringPath = Path()
        ..moveTo(x, y + 20)
        ..quadraticBezierTo(x + 4, y + 40, x, y + 60);
      canvas.drawPath(stringPath, stringPaint);
    }
  }

  void _paintBackground(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.5, size.height * 0.4),
        max(size.width, size.height) * 0.6,
        [
          const Color(0xFF1a0a0f),
          const Color(0xFF0d0508),
          const Color(0xFF000000),
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawRect(rect, paint);
  }

  void _drawHeartEmoji({
    required Canvas canvas,
    required Offset center,
    required double sizePx,
    required HeartType type,
    required double rotation,
    required int seed,
    required double alpha,
    required bool outlineOnly,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final s = sizePx / 120.0;
    canvas.scale(s, s);

    final path = _heartPath();

    if (outlineOnly) {
      final outline = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = Color.fromARGB((alpha * 255).toInt(), 255, 79, 139)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawPath(path, outline);
      canvas.restore();
      return;
    }

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = _heartShader(type, alpha);

    canvas.drawPath(path, fillPaint);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Color.fromARGB((alpha * 210).toInt(), 120, 14, 59);
    canvas.drawPath(path, stroke);

    if (type == HeartType.party) {
      _drawPartyHat(canvas, alpha);
      _drawConfetti(canvas, seed, alpha);
      _drawSparkles(canvas, seed, alpha);
    } else if (type == HeartType.lovestruck) {
      _drawLoveAura(canvas, alpha);
      _drawSparkles(canvas, seed, alpha);
    }

    canvas.restore();
  }

  void _drawLoveAura(Canvas canvas, double alpha) {
    final auraPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Color.fromARGB((alpha * 180).toInt(), 255, 105, 180)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(Offset.zero, 72 + i * 16.0, auraPaint);
    }
  }

  ui.Shader _heartShader(HeartType type, double alpha) {
    if (type == HeartType.party) {
      return ui.Gradient.linear(
        const Offset(0, -60),
        const Offset(0, 70),
        [
          Color.fromARGB((alpha * 255).toInt(), 255, 150, 200),
          Color.fromARGB((alpha * 255).toInt(), 255, 80, 150),
          Color.fromARGB((alpha * 255).toInt(), 200, 0, 100),
        ],
        [0.0, 0.5, 1.0],
      );
    } else if (type == HeartType.lovestruck) {
      return ui.Gradient.linear(
        const Offset(0, -60),
        const Offset(0, 70),
        [
          Color.fromARGB((alpha * 255).toInt(), 255, 140, 190),
          Color.fromARGB((alpha * 255).toInt(), 255, 60, 140),
          Color.fromARGB((alpha * 255).toInt(), 180, 0, 90),
        ],
        [0.0, 0.5, 1.0],
      );
    }
    return ui.Gradient.linear(
      const Offset(0, -60),
      const Offset(0, 70),
      [
        Color.fromARGB((alpha * 255).toInt(), 255, 180, 210),
        Color.fromARGB((alpha * 255).toInt(), 255, 100, 160),
        Color.fromARGB((alpha * 255).toInt(), 220, 20, 100),
      ],
      [0.0, 0.5, 1.0],
    );
  }

  Path _heartPath() {
    final path = Path();

    path.moveTo(0, -22);

    path.cubicTo(0, -55, -55, -55, -55, -10);
    path.cubicTo(-55, 20, -28, 45, 0, 62);
    path.cubicTo(28, 45, 55, 20, 55, -10);
    path.cubicTo(55, -55, 0, -55, 0, -22);

    path.close();
    return path;
  }

  void _drawPartyHat(Canvas canvas, double alpha) {
    final hat = Path()
      ..moveTo(0, -90)
      ..lineTo(-34, -45)
      ..lineTo(34, -45)
      ..close();

    final hatPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = ui.Gradient.linear(
        const Offset(0, -90),
        const Offset(0, -45),
        [
          Color.fromARGB((alpha * 255).toInt(), 255, 220, 100),
          Color.fromARGB((alpha * 255).toInt(), 255, 180, 50),
        ],
      );

    canvas.drawPath(hat, hatPaint);

    final stripe = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = Color.fromARGB((alpha * 255).toInt(), 66, 133, 244);

    canvas.drawLine(const Offset(-26, -62), const Offset(26, -62), stripe);

    final pom = Paint()
      ..style = PaintingStyle.fill
      ..color = Color.fromARGB((alpha * 255).toInt(), 255, 255, 255);

    canvas.drawCircle(const Offset(0, -90), 8, pom);
  }

  void _drawConfetti(Canvas canvas, int seed, double alpha) {
    final rnd = Random(seed);
    for (int i = 0; i < 24; i++) {
      final a = rnd.nextDouble() * pi * 2;
      final r = 78 + rnd.nextDouble() * 24;
      final p1 = Offset(cos(a) * r, sin(a) * r);
      final p2 = p1 + Offset(cos(a + 1.2) * 10, sin(a + 1.2) * 10);

      final isDot = rnd.nextBool();
      final color = _confettiColor(rnd, alpha);

      if (isDot) {
        final dot = Paint()..color = color;
        canvas.drawCircle(p1, 3 + rnd.nextDouble() * 2, dot);
      } else {
        final line = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = color;
        canvas.drawLine(p1, p2, line);
      }
    }
  }

  void _drawSparkles(Canvas canvas, int seed, double alpha) {
    final rnd = Random(seed * 31 + 7);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = Color.fromARGB((alpha * 255).toInt(), 255, 255, 255);

    for (int i = 0; i < 10; i++) {
      final a = rnd.nextDouble() * pi * 2;
      final r = 74 + rnd.nextDouble() * 28;
      final c = Offset(cos(a) * r, sin(a) * r);
      final size = 5.0 + rnd.nextDouble() * 3;
      canvas.drawLine(c + Offset(-size, 0), c + Offset(size, 0), paint);
      canvas.drawLine(c + Offset(0, -size), c + Offset(0, size), paint);
    }
  }

  Color _confettiColor(Random rnd, double alpha) {
    final options = [
      const Color(0xFFFF5252),
      const Color(0xFFFFD54F),
      const Color(0xFF42A5F5),
      const Color(0xFF66BB6A),
      const Color(0xFFFF80AB),
      const Color(0xFFB388FF),
    ];
    final c = options[rnd.nextInt(options.length)];
    return Color.fromARGB((alpha * 255).toInt(), c.red, c.green, c.blue);
  }

  @override
  bool shouldRepaint(covariant HeartCanvasPainter oldDelegate) {
    return oldDelegate.stamps != stamps ||
        oldDelegate.selected != selected ||
        oldDelegate.pulseOn != pulseOn ||
        oldDelegate.pulseAmount != pulseAmount ||
        oldDelegate.showBalloons != showBalloons;
  }
}
