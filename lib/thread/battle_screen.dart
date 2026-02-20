import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'heavy_task.dart';


/// ═══════════════════════════════════════════════
/// PERFORMANCE BATTLE — Main Thread vs Isolate
///
/// একটি smooth অ্যানিমেশন চলবে (ঘূর্ণায়মান বৃত্ত)।
/// - "Main Thread" বাটন চাপলে → অ্যানিমেশন FREEZE হবে!
/// - "Isolate" বাটন চাপলে → অ্যানিমেশন smooth থাকবে!
///
/// এটি দৃশ্যমানভাবে প্রমাণ করে কেন Isolate দরকার।
/// ═══════════════════════════════════════════════

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with TickerProviderStateMixin {
  // ──── Animation ────
  late final AnimationController _spinController;
  late final AnimationController _bounceController;
  late final AnimationController _pulseController;

  // ──── FPS Counter ────
  late final Ticker _fpsTicker;
  int _frameCount = 0;
  int _fps = 0;
  DateTime _lastFpsUpdate = DateTime.now();
  Color _fpsColor = Colors.greenAccent;

  // ──── Battle State ────
  bool _isComputing = false;
  String _mainThreadResult = '';
  String _isolateResult = '';
  String _mainThreadTime = '';
  String _isolateTime = '';
  final List<_BattleLog> _logs = [];

  // ─── কত বড় সংখ্যা পর্যন্ত প্রাইম গুনবে ───
  // ⚠️ এই সংখ্যা বাড়ালে/কমালে ভারী কাজের সময় পরিবর্তন হবে
  final int _computeLimit = 300000;

  @override
  void initState() {
    super.initState();

    // Smooth animations — UI thread block হলে এগুলো FREEZE হবে
    _spinController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    // FPS Counter — প্রতি সেকেন্ডে কতটি ফ্রেম রেন্ডার হচ্ছে
    _fpsTicker = createTicker((_) {
      _frameCount++;
      final now = DateTime.now();
      if (now.difference(_lastFpsUpdate).inMilliseconds >= 500) {
        setState(() {
          _fps = (_frameCount * 1000) ~/
              now.difference(_lastFpsUpdate).inMilliseconds;
          _frameCount = 0;
          _lastFpsUpdate = now;
          _fpsColor = _fps >= 50
              ? Colors.greenAccent
              : _fps >= 30
              ? Colors.yellowAccent
              : Colors.redAccent;
        });
      }
    })..start();

    _addLog('অ্যাপ প্রস্তুত। অ্যানিমেশন smooth চলছে।', Colors.white54);
  }

  void _addLog(String text, Color color) {
    setState(() {
      _logs.insert(0, _BattleLog(text, color, DateTime.now()));
      if (_logs.length > 20) _logs.removeLast();
    });
  }

  /// ─── 🔴 MAIN THREAD এ ভারী কাজ ───
  /// UI FREEZE হবে! অ্যানিমেশন থামবে! FPS 0 হবে!
  void _runOnMainThread() {
    if (_isComputing) return;

    setState(() {
      _isComputing = true;
      _mainThreadResult = '';
      _mainThreadTime = '';
    });
    _addLog('🔴 Main Thread এ শুরু — UI FREEZE হবে!', Colors.redAccent);

    // ⚠️ এটি synchronous ভারী কাজ!
    // Main Thread BLOCK হবে
    // অ্যানিমেশন ফ্রিজ হবে, FPS 0 হবে
    final sw = Stopwatch()..start();

    // 🚨 এই লাইন চলাকালীন UI সম্পূর্ণ অচল থাকবে!
    final count = countPrimesSync(_computeLimit);

    sw.stop();

    setState(() {
      _mainThreadResult = '$count টি প্রাইম';
      _mainThreadTime = '${sw.elapsedMilliseconds}ms';
      _isComputing = false;
    });
    _addLog('🔴 শেষ: $count primes in ${sw.elapsedMilliseconds}ms',
        Colors.redAccent);
    _addLog('👆 লক্ষ্য করুন — অ্যানিমেশন ফ্রিজ হয়েছিল!', Colors.yellowAccent);
  }

  /// ─── 🟢 ISOLATE এ ভারী কাজ ───
  /// UI SMOOTH থাকবে! অ্যানিমেশন চলবে! FPS ~60 থাকবে!
  Future<void> _runOnIsolate() async {
    if (_isComputing) return;

    setState(() {
      _isComputing = true;
      _isolateResult = '';
      _isolateTime = '';
    });
    _addLog('🟢 Isolate এ শুরু — UI smooth থাকবে!', Colors.greenAccent);

    final sw = Stopwatch()..start();

    // 🎯 Isolate.run() আলাদা thread এ কাজ চালায়
    // Main Thread মুক্ত থাকে — UI smooth!
    final count = await Isolate.run(() => countPrimesSync(_computeLimit));

    sw.stop();

    setState(() {
      _isolateResult = '$count টি প্রাইম';
      _isolateTime = '${sw.elapsedMilliseconds}ms';
      _isComputing = false;
    });
    _addLog('🟢 শেষ: $count primes in ${sw.elapsedMilliseconds}ms',
        Colors.greenAccent);
    _addLog('👆 লক্ষ্য করুন — অ্যানিমেশন smooth ছিল!', Colors.cyanAccent);
  }

  @override
  void dispose() {
    _spinController.dispose();
    _bounceController.dispose();
    _pulseController.dispose();
    _fpsTicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF020617), Color(0xFF0F172A)],
    );

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('⚔️ Performance Battle'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Jank Detector / Smoothness Indicator ──
              _buildJankDetector(),
              const SizedBox(height: 20),

              // ── Battle Buttons ──
              _buildBattleButtons(),
              const SizedBox(height: 16),

              // ── Results Comparison ──
              _buildResults(),
              const SizedBox(height: 16),

              // ── Battle Log ──
              _buildBattleLog(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJankDetector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const Text('🎯 Smoothness Detector',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            'Main Thread ব্লক হলে নিচের অ্যানিমেশন থেমে যাবে',
            style:
            TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // ── Animations ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Spinning Ring
              RotationTransition(
                turns: _spinController,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: [
                        Colors.blue,
                        Colors.purple,
                        Colors.red,
                        Colors.orange,
                        Colors.blue,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        color: Color(0xFF111827),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),

              // Bouncing Balls
              Column(
                children: [
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -0.5),
                      end: const Offset(0, 0.5),
                    ).animate(CurvedAnimation(
                      parent: _bounceController,
                      curve: Curves.easeInOut,
                    )),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.cyanAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyan.withOpacity(0.4),
                            blurRadius: 12,
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.5),
                      end: const Offset(0, -0.5),
                    ).animate(CurvedAnimation(
                      parent: _bounceController,
                      curve: Curves.easeInOut,
                    )),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.withOpacity(0.4),
                            blurRadius: 12,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Pulsing circle + FPS Meter
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 0.7 + _pulseController.value * 0.6;
                  return Column(
                    children: [
                      Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.greenAccent.withOpacity(
                                0.3 + _pulseController.value * 0.4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(
                                    0.2 * _pulseController.value),
                                blurRadius: 20,
                              )
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.speed, size: 14, color: _fpsColor),
                            const SizedBox(width: 4),
                            Text(
                              'FPS: $_fps',
                              style: TextStyle(
                                fontSize: 12,
                                color: _fpsColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBattleButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const Text(
            '⚔️ Main Thread vs Isolate',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '$_computeLimit পর্যন্ত প্রাইম নাম্বার গোনা হবে।\nMain Thread এ করলে UI আটকে যাবে, Isolate এ করলে smooth থাকবে।',
            style:
            TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isComputing ? null : _runOnMainThread,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent.withOpacity(0.9),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('Run on Main Thread'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isComputing ? null : _runOnIsolate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent.withOpacity(0.9),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.memory),
                  label: const Text('Run on Isolate'),
                ),
              ),
            ],
          ),
          if (_isComputing) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(
                  'ভারী কাজ চলছে...',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResults() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 ফলাফল তুলনা',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildResultCard(
                  title: 'Main Thread',
                  time: _mainThreadTime,
                  result: _mainThreadResult,
                  color: Colors.redAccent,
                  icon: Icons.warning_amber_rounded,
                  hint:
                  'UI ফ্রিজ হয়েছিল, ইউজার ইনপুট রেসপন্স করেনি, অ্যানিমেশন থেমে গিয়েছিল।',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildResultCard(
                  title: 'Isolate',
                  time: _isolateTime,
                  result: _isolateResult,
                  color: Colors.greenAccent,
                  icon: Icons.memory,
                  hint:
                  'UI smooth ছিল, ইনপুট কাজ করেছে, অ্যানিমেশন থেমে যায়নি।',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard({
    required String title,
    required String time,
    required String result,
    required Color color,
    required IconData icon,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'সময়: ${time.isEmpty ? '—' : time}',
            style:
            TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8)),
          ),
          const SizedBox(height: 4),
          Text(
            'ফলাফল: ${result.isEmpty ? '—' : result}',
            style:
            TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8)),
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            style:
            TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildBattleLog() {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📜 Battle Log',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              reverse: false,
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '[${log.time.hour.toString().padLeft(2, '0')}:'
                            '${log.time.minute.toString().padLeft(2, '0')}:'
                            '${log.time.second.toString().padLeft(2, '0')}] ',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          log.text,
                          style: TextStyle(
                            fontSize: 12,
                            color: log.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BattleLog {
  final String text;
  final Color color;
  final DateTime time;

  _BattleLog(this.text, this.color, this.time);
}