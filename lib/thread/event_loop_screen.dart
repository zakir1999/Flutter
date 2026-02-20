import 'dart:async';
import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════
/// EVENT LOOP VISUALIZER
///
/// Dart এর Event Loop কিভাবে কাজ করে তা দেখায়:
/// 1. Synchronous কোড সবার আগে চলে
/// 2. Microtask Queue দ্বিতীয়ে চলে
/// 3. Event Queue সবশেষে চলে
/// ═══════════════════════════════════════════════

class EventLoopScreen extends StatefulWidget {
  const EventLoopScreen({super.key});

  @override
  State<EventLoopScreen> createState() => _EventLoopScreenState();
}

class _EventLoopScreenState extends State<EventLoopScreen>
    with TickerProviderStateMixin {
  final List<_QueueItem> _syncQueue = [];
  final List<_QueueItem> _microtaskQueue = [];
  final List<_QueueItem> _eventQueue = [];
  final List<_LogEntry> _executionLog = [];
  bool _isRunning = false;
  String _currentPhase = '';
  int _executionOrder = 0;

  // ─── কোড যা Event Loop এ চলবে ───
  final List<_CodeLine> _codeLines = [
    _CodeLine("print('1️⃣ Sync First')", 'sync', Colors.greenAccent),
    _CodeLine("Future.microtask(() => 'MT-1')", 'microtask', Colors.orangeAccent),
    _CodeLine("Future(() => 'Event-1')", 'event', Colors.lightBlueAccent),
    _CodeLine("scheduleMicrotask(() => 'MT-2')", 'microtask', Colors.orangeAccent),
    _CodeLine("Future(() => 'Event-2')", 'event', Colors.lightBlueAccent),
    _CodeLine("print('2️⃣ Sync Last')", 'sync', Colors.greenAccent),
  ];

  int _highlightedLine = -1;

  /// ─── ডেমো চালানো ───
  Future<void> _runDemo() async {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
      _syncQueue.clear();
      _microtaskQueue.clear();
      _eventQueue.clear();
      _executionLog.clear();
      _executionOrder = 0;
      _highlightedLine = -1;
    });

    // ──── Phase 1: কোড পার্স করা (Queue তে ঢোকানো) ────
    setState(() => _currentPhase = '📝 কোড পার্স হচ্ছে...');

    for (int i = 0; i < _codeLines.length; i++) {
      final line = _codeLines[i];
      setState(() => _highlightedLine = i);
      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        switch (line.type) {
          case 'sync':
            _syncQueue.add(_QueueItem(line.code, line.color));
            break;
          case 'microtask':
            _microtaskQueue.add(_QueueItem(line.code, line.color));
            break;
          case 'event':
            _eventQueue.add(_QueueItem(line.code, line.color));
            break;
        }
      });
    }

    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _highlightedLine = -1);

    // ──── Phase 2: Sync Queue প্রসেস ────
    setState(() => _currentPhase = '⚡ Synchronous কোড চলছে...');
    await Future.delayed(const Duration(milliseconds: 400));
    while (_syncQueue.isNotEmpty) {
      final item = _syncQueue.removeAt(0);
      setState(() {
        _executionOrder++;
        _executionLog.add(_LogEntry(
          item.label, item.color, _executionOrder, 'SYNC',
        ));
      });
      await Future.delayed(const Duration(milliseconds: 600));
    }

    // ──── Phase 3: Microtask Queue প্রসেস ────
    setState(() => _currentPhase = '🔶 Microtask Queue চলছে...');
    await Future.delayed(const Duration(milliseconds: 400));
    while (_microtaskQueue.isNotEmpty) {
      final item = _microtaskQueue.removeAt(0);
      setState(() {
        _executionOrder++;
        _executionLog.add(_LogEntry(
          item.label, item.color, _executionOrder, 'MICRO',
        ));
      });
      await Future.delayed(const Duration(milliseconds: 600));
    }

    // ──── Phase 4: Event Queue প্রসেস ────
    setState(() => _currentPhase = '🔵 Event Queue চলছে...');
    await Future.delayed(const Duration(milliseconds: 400));
    while (_eventQueue.isNotEmpty) {
      final item = _eventQueue.removeAt(0);
      setState(() {
        _executionOrder++;
        _executionLog.add(_LogEntry(
          item.label, item.color, _executionOrder, 'EVENT',
        ));
      });
      await Future.delayed(const Duration(milliseconds: 600));
    }

    setState(() {
      _currentPhase = '✅ সব কাজ সম্পন্ন!';
      _isRunning = false;
    });
  }

  /// ─── আসল Dart Event Loop ডেমো ───
  void _runRealDemo() {
    setState(() {
      _executionLog.clear();
      _executionOrder = 0;
      _currentPhase = '🔬 আসল Dart Event Loop চলছে...';
    });

    // এটি আসলেই Dart এর Event Loop মেকানিজম ব্যবহার করে!
    int order = 0;

    // Sync
    setState(() {
      _executionLog.add(_LogEntry(
        "print('Sync-1')", Colors.greenAccent, ++order, 'SYNC',
      ));
    });

    // Microtask Queue তে যাবে
    Future.microtask(() {
      setState(() {
        _executionLog.add(_LogEntry(
          'Future.microtask()', Colors.orangeAccent, ++order, 'MICRO',
        ));
      });
    });

    // Event Queue তে যাবে
    Future(() {
      setState(() {
        _executionLog.add(_LogEntry(
          'Future()', Colors.lightBlueAccent, ++order, 'EVENT',
        ));
      });
    });

    // Microtask Queue তে যাবে
    scheduleMicrotask(() {
      setState(() {
        _executionLog.add(_LogEntry(
          'scheduleMicrotask()', Colors.orangeAccent, ++order, 'MICRO',
        ));
      });
    });

    // Event Queue তে যাবে
    Future(() {
      setState(() {
        _executionLog.add(_LogEntry(
          'Future()-2', Colors.lightBlueAccent, ++order, 'EVENT',
        ));
        _currentPhase = '✅ আসল Event Loop ডেমো সম্পন্ন!';
      });
    });

    // Sync
    setState(() {
      _executionLog.add(_LogEntry(
        "print('Sync-2')", Colors.greenAccent, ++order, 'SYNC',
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔄 Event Loop Visualizer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Phase Indicator ───
            if (_currentPhase.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  _currentPhase,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),

            // ─── Code Block ───
            _buildSection('📝 কোড', _buildCodeBlock()),
            const SizedBox(height: 16),

            // ─── Buttons ───
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? null : _runDemo,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('ভিজুয়াল ডেমো'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667EEA),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRunning ? null : _runRealDemo,
                    icon: const Icon(Icons.science_rounded),
                    label: const Text('আসল ডেমো'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF764BA2),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ─── Three Queues ───
            Row(
              children: [
                Expanded(child: _buildQueue('⚡ Sync', _syncQueue, Colors.greenAccent)),
                const SizedBox(width: 8),
                Expanded(child: _buildQueue('🔶 Micro', _microtaskQueue, Colors.orangeAccent)),
                const SizedBox(width: 8),
                Expanded(child: _buildQueue('🔵 Event', _eventQueue, Colors.lightBlueAccent)),
              ],
            ),
            const SizedBox(height: 20),

            // ─── Execution Log ───
            _buildSection('📋 Execution Order (চলার ক্রম)', _buildExecutionLog()),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70,
        )),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildCodeBlock() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(_codeLines.length, (i) {
          final line = _codeLines[i];
          final isHighlighted = _highlightedLine == i;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? line.color.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: isHighlighted
                  ? Border.all(color: line.color.withOpacity(0.4))
                  : null,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  child: Text('${i + 1}',
                      style: TextStyle(color: Colors.white24, fontSize: 11)),
                ),
                Container(
                  width: 8, height: 8,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: line.color, shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(line.code,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: isHighlighted ? Colors.white : Colors.white60,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildQueue(String title, List<_QueueItem> items, Color color) {
    return Container(
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.bold, color: color,
          )),
          const Divider(height: 12, color: Colors.white10),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('খালি', style: TextStyle(
                color: Colors.white24, fontSize: 11,
              )),
            ),
          ...items.map((item) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            padding: const EdgeInsets.all(6),
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: item.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.label.length > 20
                  ? '${item.label.substring(0, 20)}...'
                  : item.label,
              style: TextStyle(fontSize: 9, color: item.color),
              textAlign: TextAlign.center,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildExecutionLog() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: _executionLog.isEmpty
          ? const Text('ডেমো চালান...',
          style: TextStyle(color: Colors.white24, fontSize: 13))
          : Column(
        children: _executionLog.map((log) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: log.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('${log.order}',
                      style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold,
                        color: log.color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: log.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(log.tag,
                    style: TextStyle(
                      fontSize: 9, color: log.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(log.label,
                    style: const TextStyle(
                      fontSize: 12, fontFamily: 'monospace',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _QueueItem {
  final String label;
  final Color color;
  _QueueItem(this.label, this.color);
}

class _LogEntry {
  final String label;
  final Color color;
  final int order;
  final String tag;
  _LogEntry(this.label, this.color, this.order, this.tag);
}

class _CodeLine {
  final String code;
  final String type;
  final Color color;
  _CodeLine(this.code, this.type, this.color);
}