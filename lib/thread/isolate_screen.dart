import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'heavy_task.dart';


/// ═══════════════════════════════════════════════
/// ISOLATE VISUALIZER
///
/// দেখায়:
/// 1. compute() — সহজ একবারের কাজ
/// 2. Isolate.run() — আধুনিক পদ্ধতি
/// 3. Manual Isolate — Progress সহ দু'পক্ষীয় যোগাযোগ
/// ═══════════════════════════════════════════════

class IsolateScreen extends StatefulWidget {
  const IsolateScreen({super.key});

  @override
  State<IsolateScreen> createState() => _IsolateScreenState();
}

class _IsolateScreenState extends State<IsolateScreen> {
  // ──── Demo 1: compute() ────
  String _computeResult = '';
  bool _computeRunning = false;
  String _computeTime = '';

  // ──── Demo 2: Isolate.run() ────
  String _isoRunResult = '';
  bool _isoRunRunning = false;
  String _isoRunTime = '';

  // ──── Demo 3: Manual Isolate with Progress ────
  double _manualProgress = 0;
  String _manualStatus = 'প্রস্তুত';
  int _primesFound = 0;
  bool _manualRunning = false;
  String _manualTime = '';
  List<int> _lastPrimes = [];
  Isolate? _workerIsolate;

  /// ──── Demo 1: compute() ────
  Future<void> _runCompute() async {
    setState(() {
      _computeRunning = true;
      _computeResult = '';
      _computeTime = '';
    });

    final sw = Stopwatch()..start();

    // compute() ফাংশন আলাদা Isolate এ কাজ চালায়
    // ⚠️ Top-level / static function দিতে হবে
    final count = await compute(computePrimes, 200000);

    sw.stop();
    setState(() {
      _computeResult = '📊 2 থেকে 200,000 পর্যন্ত $count টি প্রাইম পাওয়া গেছে';
      _computeTime = '⏱️ সময়: ${sw.elapsedMilliseconds}ms';
      _computeRunning = false;
    });
  }

  /// ──── Demo 2: Isolate.run() ────
  Future<void> _runIsolateRun() async {
    setState(() {
      _isoRunRunning = true;
      _isoRunResult = '';
      _isoRunTime = '';
    });

    final sw = Stopwatch()..start();
    final limit = 200000;

    // Isolate.run() — closure support আছে!
    final count = await Isolate.run(() {
      // এই পুরো ব্লক আলাদা Isolate এ চলবে
      int c = 0;
      for (int i = 2; i <= limit; i++) {
        bool isPrime = true;
        for (int j = 2; j * j <= i; j++) {
          if (i % j == 0) {
            isPrime = false;
            break;
          }
        }
        if (isPrime) c++;
      }
      return c;
    });

    sw.stop();
    setState(() {
      _isoRunResult = '📊 2 থেকে $limit পর্যন্ত $count টি প্রাইম পাওয়া গেছে';
      _isoRunTime = '⏱️ সময়: ${sw.elapsedMilliseconds}ms';
      _isoRunRunning = false;
    });
  }

  /// ──── Demo 3: Manual Isolate with Progress ────
  Future<void> _runManualIsolate() async {
    if (_manualRunning) return;
    setState(() {
      _manualRunning = true;
      _manualProgress = 0;
      _primesFound = 0;
      _manualStatus = 'Isolate তৈরি হচ্ছে...';
      _manualTime = '';
      _lastPrimes = [];
    });

    final receivePort = ReceivePort();
    final sw = Stopwatch()..start();

    // Manual Isolate তৈরি — দু'দিকে মেসেজ পাঠানো যায়
    _workerIsolate = await Isolate.spawn(
      _primeWorkerEntryPoint,
      receivePort.sendPort,
    );

    receivePort.listen((message) {
      if (message is Map<String, dynamic>) {
        final type = message['type'];

        if (type == 'progress') {
          setState(() {
            _manualProgress = message['progress'];
            _primesFound = message['count'];
            _manualStatus = 'খুঁজছে... ${(_manualProgress * 100).toStringAsFixed(1)}%';
            final primes = message['recentPrimes'] as List<dynamic>;
            _lastPrimes = primes.cast<int>();
          });
        } else if (type == 'done') {
          sw.stop();
          setState(() {
            _manualProgress = 1.0;
            _primesFound = message['totalCount'];
            _manualStatus = '✅ সম্পন্ন!';
            _manualTime = '⏱️ সময়: ${sw.elapsedMilliseconds}ms';
            _manualRunning = false;
          });
          _workerIsolate?.kill();
          receivePort.close();
        }
      }
    });
  }

  @override
  void dispose() {
    _workerIsolate?.kill();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧮 Isolate Workshop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Demo 1: compute() ──
            _buildCard(
              icon: '⚡',
              title: 'compute()',
              description: 'সবচেয়ে সহজ। একটি ফাংশন আলাদা Isolate এ চালায়।',
              accentColor: const Color(0xFF667EEA),
              result: _computeResult,
              time: _computeTime,
              isRunning: _computeRunning,
              onRun: _runCompute,
            ),
            const SizedBox(height: 16),

            // ── Demo 2: Isolate.run() ──
            _buildCard(
              icon: '🚀',
              title: 'Isolate.run()',
              description: 'Dart 2.19+। Closure support আছে — বাইরের variable ব্যবহার করা যায়!',
              accentColor: const Color(0xFF38EF7D),
              result: _isoRunResult,
              time: _isoRunTime,
              isRunning: _isoRunRunning,
              onRun: _runIsolateRun,
            ),
            const SizedBox(height: 16),

            // ── Demo 3: Manual Isolate ──
            _buildManualIsolateCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String icon,
    required String title,
    required String description,
    required Color accentColor,
    required String result,
    required String time,
    required bool isRunning,
    required VoidCallback onRun,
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
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: accentColor,
              )),
            ],
          ),
          const SizedBox(height: 6),
          Text(description,
              style: const TextStyle(fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 14),

          if (isRunning)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(child: CircularProgressIndicator()),
            ),

          if (result.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result, style: const TextStyle(fontSize: 14)),
                  if (time.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(time, style: TextStyle(
                      fontSize: 13, color: accentColor,
                      fontWeight: FontWeight.bold,
                    )),
                  ],
                ],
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
              child: Text(isRunning ? 'প্রসেসিং...' : '▶ চালান'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualIsolateCard() {
    const accent = Color(0xFFF7971E);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🔧', style: TextStyle(fontSize: 24)),
              SizedBox(width: 10),
              Text('Manual Isolate', style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: accent,
              )),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'SendPort/ReceivePort দিয়ে দু\'দিকে মেসেজ পাঠানো। '
                'Progress আপডেট সহ ৫ লক্ষ পর্যন্ত প্রাইম খোঁজা হবে।',
            style: TextStyle(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 16),

          // Progress
          Row(
            children: [
              SizedBox(
                width: 70, height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 70, height: 70,
                      child: CircularProgressIndicator(
                        value: _manualProgress,
                        strokeWidth: 6,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation(accent),
                      ),
                    ),
                    Text(
                      '${(_manualProgress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_manualStatus,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('প্রাইম পাওয়া গেছে: $_primesFound',
                        style: const TextStyle(fontSize: 13, color: Colors.white70)),
                    if (_manualTime.isNotEmpty)
                      Text(_manualTime, style: const TextStyle(
                        fontSize: 13, color: accent, fontWeight: FontWeight.bold,
                      )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Recent primes
          if (_lastPrimes.isNotEmpty) ...[
            const Text('সর্বশেষ প্রাইম:',
                style: TextStyle(fontSize: 12, color: Colors.white38)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _lastPrimes.map((p) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('$p', style: const TextStyle(
                  fontSize: 11, color: accent, fontFamily: 'monospace',
                )),
              )).toList(),
            ),
            const SizedBox(height: 12),
          ],

          // Linear progress
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _manualProgress,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation(accent),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _manualRunning ? null : _runManualIsolate,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
              ),
              child: Text(_manualRunning ? 'খুঁজছে...' : '▶ প্রাইম খুঁজুন'),
            ),
          ),
        ],
      ),
    );
  }
}

/// ═══════════════════════════════════════════════
/// Top-level function — Manual Isolate এর entry point
/// ⚠️ এটি class এর বাইরে থাকতে হবে
/// ═══════════════════════════════════════════════
void _primeWorkerEntryPoint(SendPort mainSendPort) {
  const limit = 500000;
  int count = 0;
  final recentPrimes = <int>[];

  for (int i = 2; i <= limit; i++) {
    bool isPrime = true;
    for (int j = 2; j * j <= i; j++) {
      if (i % j == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) {
      count++;
      recentPrimes.add(i);
      if (recentPrimes.length > 8) recentPrimes.removeAt(0);
    }

    // প্রতি ৫০০০ নম্বরে progress পাঠাও
    if (i % 5000 == 0) {
      mainSendPort.send({
        'type': 'progress',
        'progress': i / limit,
        'count': count,
        'recentPrimes': List<int>.from(recentPrimes),
      });
    }
  }

  // কাজ শেষ!
  mainSendPort.send({
    'type': 'done',
    'totalCount': count,
  });
}