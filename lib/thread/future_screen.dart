import 'dart:async';
import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════
/// FUTURE / ASYNC-AWAIT VISUALIZER
///
/// দেখায়:
/// 1. সাধারণ Future (async/await)
/// 2. Future.wait() — সব একসাথে, সবচেয়ে ধীর যতটুকু সময়
/// 3. Sequential vs Parallel তুলনা
/// 4. Future.any() — যেটা আগে শেষ সেটাই
/// 5. Error Handling
/// ═══════════════════════════════════════════════

class FutureScreen extends StatefulWidget {
  const FutureScreen({super.key});

  @override
  State<FutureScreen> createState() => _FutureScreenState();
}

class _FutureScreenState extends State<FutureScreen> {
  // ──── Demo 1: Future.wait ────
  final List<_TaskState> _parallelTasks = [
    _TaskState('👤 User API', 2000, const Color(0xFF667EEA)),
    _TaskState('📦 Orders API', 3000, const Color(0xFF38EF7D)),
    _TaskState('🔔 Notifications', 1000, const Color(0xFFF7971E)),
  ];
  bool _parallelRunning = false;
  String _parallelTime = '';

  // ──── Demo 2: Sequential ────
  final List<_TaskState> _sequentialTasks = [
    _TaskState('👤 User API', 2000, const Color(0xFF667EEA)),
    _TaskState('📦 Orders API', 3000, const Color(0xFF38EF7D)),
    _TaskState('🔔 Notifications', 1000, const Color(0xFFF7971E)),
  ];
  bool _sequentialRunning = false;
  String _sequentialTime = '';

  // ──── Demo 3: Future.any ────
  final List<_TaskState> _raceTasks = [
    _TaskState('🌍 Server Asia', 3000, const Color(0xFFEB3349)),
    _TaskState('🌎 Server US', 1500, const Color(0xFF38EF7D)),
    _TaskState('🌏 Server EU', 2000, const Color(0xFF667EEA)),
  ];
  bool _raceRunning = false;
  String _raceWinner = '';

  // ──── Demo 4: Error Handling ────
  String _errorResult = '';
  bool _errorRunning = false;

  /// ─── Parallel Execution (Future.wait) ───
  Future<void> _runParallel() async {
    setState(() {
      _parallelRunning = true;
      _parallelTime = '';
      for (final t in _parallelTasks) {
        t.reset();
      }
    });

    final stopwatch = Stopwatch()..start();

    // Future.wait: সব Future একসাথে শুরু হয়
    await Future.wait(
      _parallelTasks.map((task) => _simulateTask(task)),
    );

    stopwatch.stop();
    setState(() {
      _parallelRunning = false;
      _parallelTime = '⏱️ মোট সময়: ${stopwatch.elapsedMilliseconds}ms '
          '(সবচেয়ে ধীরটির সমান!)';
    });
  }

  /// ─── Sequential Execution ───
  Future<void> _runSequential() async {
    setState(() {
      _sequentialRunning = true;
      _sequentialTime = '';
      for (final t in _sequentialTasks) {
        t.reset();
      }
    });

    final stopwatch = Stopwatch()..start();

    // একটার পর একটা — ধীর!
    for (final task in _sequentialTasks) {
      await _simulateTask(task);
    }

    stopwatch.stop();
    setState(() {
      _sequentialRunning = false;
      _sequentialTime = '⏱️ মোট সময়: ${stopwatch.elapsedMilliseconds}ms '
          '(সবগুলোর যোগফল!)';
    });
  }

  /// ─── Race (Future.any) ───
  Future<void> _runRace() async {
    setState(() {
      _raceRunning = true;
      _raceWinner = '';
      for (final t in _raceTasks) {
        t.reset();
      }
    });

    // সব শুরু করো, কিন্তু progress ও দেখাও
    final futures = _raceTasks.map((t) => _simulateTask(t)).toList();

    // Future.any: যেটা আগে শেষ সেটা জিতবে!
    final winner = await Future.any(
      _raceTasks.asMap().entries.map((e) async {
        await futures[e.key];
        return e.value.name;
      }),
    );

    setState(() {
      _raceWinner = '🏆 বিজয়ী: $winner';
      _raceRunning = false;
    });

    // বাকিগুলো শেষ হতে দাও
    await Future.wait(futures);
    setState(() {}); // UI আপডেট
  }

  /// ─── Error Handling Demo ───
  Future<void> _runErrorDemo() async {
    setState(() {
      _errorRunning = true;
      _errorResult = '';
    });

    try {
      // এই Future intentionally error throw করবে
      final result = await _failingTask();
      setState(() => _errorResult = '✅ সফল: $result');
    } catch (e) {
      setState(() => _errorResult = '❌ catch এ ধরা পড়েছে: $e');
    } finally {
      setState(() {
        _errorResult += '\n🏁 finally block চলেছে';
        _errorRunning = false;
      });
    }
  }

  Future<String> _failingTask() async {
    await Future.delayed(const Duration(seconds: 1));
    throw Exception('সার্ভার ৫০০ Error!');
  }

  /// ─── Task Simulator (with progress) ───
  Future<void> _simulateTask(_TaskState task) async {
    setState(() => task.status = _Status.running);
    const steps = 20;
    final stepDuration = task.durationMs ~/ steps;

    for (int i = 0; i <= steps; i++) {
      await Future.delayed(Duration(milliseconds: stepDuration));
      setState(() => task.progress = i / steps);
    }

    setState(() => task.status = _Status.done);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('⏳ Future / async-await')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Demo 1: Future.wait (Parallel) ──
            _buildDemoCard(
              title: '🚀 Future.wait() — Parallel Execution',
              description: 'তিনটি API একসাথে কল হবে। মোট সময় = সবচেয়ে ধীরটির সমান',
              tasks: _parallelTasks,
              timeText: _parallelTime,
              isRunning: _parallelRunning,
              onRun: _runParallel,
              accentColor: const Color(0xFF667EEA),
            ),
            const SizedBox(height: 16),

            // ── Demo 2: Sequential ──
            _buildDemoCard(
              title: '🐌 Sequential — একটার পর একটা',
              description: 'একটা শেষ হলে পরেরটা শুরু। মোট সময় = সবগুলোর যোগফল',
              tasks: _sequentialTasks,
              timeText: _sequentialTime,
              isRunning: _sequentialRunning,
              onRun: _runSequential,
              accentColor: const Color(0xFFF7971E),
            ),
            const SizedBox(height: 16),

            // ── Demo 3: Future.any (Race) ──
            _buildDemoCard(
              title: '🏁 Future.any() — Race!',
              description: 'তিন সার্ভারে কল, যেটা আগে respond করে সেটাই winner!',
              tasks: _raceTasks,
              timeText: _raceWinner,
              isRunning: _raceRunning,
              onRun: _runRace,
              accentColor: const Color(0xFFEB3349),
            ),
            const SizedBox(height: 16),

            // ── Demo 4: Error Handling ──
            _buildErrorCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoCard({
    required String title,
    required String description,
    required List<_TaskState> tasks,
    required String timeText,
    required bool isRunning,
    required VoidCallback onRun,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold, color: accentColor,
          )),
          const SizedBox(height: 4),
          Text(description, style: const TextStyle(
            fontSize: 12, color: Colors.white54,
          )),
          const SizedBox(height: 14),

          // Tasks
          ...tasks.map((task) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Text(task.name, style: const TextStyle(fontSize: 13)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: task.progress,
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation(
                        task.status == _Status.done
                            ? Colors.green
                            : task.color,
                      ),
                      minHeight: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  task.status == _Status.done
                      ? Icons.check_circle
                      : task.status == _Status.running
                      ? Icons.hourglass_top
                      : Icons.circle_outlined,
                  size: 18,
                  color: task.status == _Status.done
                      ? Colors.green
                      : Colors.white30,
                ),
              ],
            ),
          )),

          if (timeText.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(timeText,
                style: const TextStyle(fontSize: 13, color: Colors.greenAccent),
                textAlign: TextAlign.center,
              ),
            ),

          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isRunning ? null : onRun,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
              ),
              child: Text(isRunning ? 'চলছে...' : '▶ চালান'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.red.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🛡️ Error Handling (try-catch-finally)',
            style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 4),
          const Text('ইচ্ছাকৃত Error throw করে catch ও finally দেখানো হবে',
            style: TextStyle(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 14),
          if (_errorResult.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_errorResult,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _errorRunning ? null : _runErrorDemo,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(_errorRunning ? 'চলছে...' : '▶ Error ডেমো'),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Status { idle, running, done }

class _TaskState {
  final String name;
  final int durationMs;
  final Color color;
  double progress = 0;
  _Status status = _Status.idle;

  _TaskState(this.name, this.durationMs, this.color);

  void reset() {
    progress = 0;
    status = _Status.idle;
  }
}