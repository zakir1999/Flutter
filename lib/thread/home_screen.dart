import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'event_loop_screen.dart';
import 'future_screen.dart';
import 'stream_screen.dart';
import 'isolate_screen.dart';
import 'battle_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _bgController;
  late final List<AnimationController> _cardControllers;
  late final List<Animation<Offset>> _cardAnimations;

  final List<_ConceptCard> _concepts = [
    _ConceptCard(
      icon: Icons.loop_rounded,
      title: 'Event Loop',
      subtitle: 'Sync • Microtask • Event Queue',
      gradient: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
      screen: const EventLoopScreen(),
    ),
    _ConceptCard(
      icon: Icons.schedule_rounded,
      title: 'Future / async-await',
      subtitle: 'Future.wait • Future.any • Error Handling',
      gradient: [const Color(0xFF00C9FF), const Color(0xFF92FE9D)],
      screen: const FutureScreen(),
    ),
    _ConceptCard(
      icon: Icons.stream_rounded,
      title: 'Stream',
      subtitle: 'Live Chart • StreamBuilder • Broadcast',
      gradient: [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      screen: const StreamScreen(),
    ),
    _ConceptCard(
      icon: Icons.memory_rounded,
      title: 'Isolate',
      subtitle: 'compute() • Isolate.run • Manual Isolate',
      gradient: [const Color(0xFFF7971E), const Color(0xFFFFD200)],
      screen: const IsolateScreen(),
    ),
    _ConceptCard(
      icon: Icons.sports_mma_rounded,
      title: 'Performance Battle',
      subtitle: 'Main Thread vs Isolate — দেখুন পার্থক্য!',
      gradient: [const Color(0xFFEB3349), const Color(0xFFF45C43)],
      screen: const BattleScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();

    _cardControllers = List.generate(_concepts.length, (i) {
      return AnimationController(
        duration: Duration(milliseconds: 500 + i * 120),
        vsync: this,
      )..forward();
    });

    _cardAnimations = _cardControllers.map((c) {
      return Tween<Offset>(
        begin: const Offset(0, 0.5),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: c, curve: Curves.easeOutCubic));
    }).toList();
  }

  @override
  void dispose() {
    _bgController.dispose();
    for (final c in _cardControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ─── Animated Background ───
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, _) {
              return CustomPaint(
                painter: _BgPainter(_bgController.value),
                size: Size.infinite,
              );
            },
          ),

          // ─── Content ───
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // ─── Title ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text('🧵', style: TextStyle(fontSize: 28)),
                          ),
                          const SizedBox(width: 14),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Thread Master',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'Flutter Threading Visualizer',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.green.withOpacity(0.3),
                          ),
                        ),
                        child: const Text(
                          '৫টি কনসেপ্ট • ইন্টারেক্টিভ ডেমো • রিয়েল-টাইম ভিজুয়ালাইজেশন',
                          style: TextStyle(fontSize: 11, color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ─── Concept Cards ───
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _concepts.length,
                    itemBuilder: (context, index) {
                      final concept = _concepts[index];
                      return SlideTransition(
                        position: _cardAnimations[index],
                        child: FadeTransition(
                          opacity: _cardControllers[index],
                          child: _buildCard(concept, index),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(_ConceptCard concept, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => concept.screen,
            transitionsBuilder: (_, anim, __, child) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.1, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: anim, curve: Curves.easeOutCubic,
                  )),
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              concept.gradient[0].withOpacity(0.15),
              concept.gradient[1].withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: concept.gradient[0].withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: concept.gradient),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: concept.gradient[0].withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(concept.icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    concept.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    concept.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: concept.gradient[0],
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConceptCard {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final Widget screen;

  _ConceptCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.screen,
  });
}

// ─── Animated Background Painter ───
class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Floating circles
    for (int i = 0; i < 5; i++) {
      final phase = t * 2 * math.pi + i * 1.2;
      final x = size.width * (0.2 + 0.6 * math.sin(phase + i));
      final y = size.height * (0.15 + 0.7 * math.cos(phase * 0.7 + i));
      final radius = 80.0 + 40 * math.sin(phase);

      paint.shader = RadialGradient(
        colors: [
          const Color(0xFF6C63FF).withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(x, y), radius: radius),
      );

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BgPainter old) => true;
}