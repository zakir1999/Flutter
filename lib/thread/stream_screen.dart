import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// রিয়েল-টাইম Stream ডেমো:
/// - সেন্সর মতো data আসবে প্রতি ২০০ms পরপর
/// - Live chart, gauge, এবং লিস্ট একসাথে আপডেট হবে
/// - Pause / Resume, Clear, ইত্যাদি

class StreamScreen extends StatefulWidget {
  const StreamScreen({super.key});

  @override
  State<StreamScreen> createState() => _StreamScreenState();
}

class _StreamScreenState extends State<StreamScreen> {
  late final StreamController<double> _sensorController;
  late final Stream<double> _sensorStream;
  Timer? _timer;

  final List<double> _lastValues = [];
  bool _isRunning = true;

  @override
  void initState() {
    super.initState();

    _sensorController = StreamController<double>.broadcast();
    _sensorStream = _sensorController.stream;

    _startGenerating();
  }

  void _startGenerating() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!_isRunning) return;

      // নকল সেন্সর ডেটা: 0 - 100 এর মধ্যে random মান
      final value = 50 +
          40 * math.sin(timer.tick / 5) +
          math.Random().nextDouble() * 10;
      _sensorController.add(value);
    });
  }

  void _toggleRunning() {
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void _clearHistory() {
    setState(() {
      _lastValues.clear();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sensorController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF020617), Color(0xFF111827)],
    );

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('📡 Live Stream Demo'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder<double>(
            stream: _sensorStream,
            builder: (context, snapshot) {
              final value = snapshot.data ?? 50.0;

              if (snapshot.hasData) {
                // history আপডেট
                _lastValues.add(value);
                if (_lastValues.length > 50) {
                  _lastValues.removeAt(0);
                }
              }

              return Column(
                children: [
                  _buildHeader(value),
                  const SizedBox(height: 16),
                  _buildGauge(value),
                  const SizedBox(height: 16),
                  _buildChart(),
                  const SizedBox(height: 16),
                  _buildControls(),
                  const SizedBox(height: 12),
                  _buildLogList(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.podcasts_rounded,
            color: _isRunning ? Colors.greenAccent : Colors.redAccent,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isRunning ? 'Streaming Live Data...' : 'Paused',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:
                    _isRunning ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'প্রতি ২০০ms পরপর নতুন ডেটা আসছে (Stream.periodic এর মতো আচরণ)',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              children: [
                const Text(
                  'CURRENT',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.1,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyanAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGauge(double value) {
    final normalized = (value.clamp(0, 100)) / 100.0;

    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Stack(
        children: [
          Center(
            child: CustomPaint(
              painter: _GaugePainter(normalized),
              child: const SizedBox.expand(),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyanAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'SENSOR VALUE',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: CustomPaint(
        painter: _ChartPainter(_lastValues),
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _toggleRunning,
            style: ElevatedButton.styleFrom(
              backgroundColor:
              _isRunning ? Colors.orangeAccent : Colors.greenAccent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
            label: Text(_isRunning ? 'Pause Stream' : 'Resume Stream'),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: _clearHistory,
          icon: const Icon(Icons.delete_outline),
          color: Colors.redAccent,
        )
      ],
    );
  }

  Widget _buildLogList() {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF020617),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🔥 Latest Values',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _lastValues.isEmpty
                  ? Center(
                child: Text(
                  'কোনো ডেটা নেই। Stream শুরু হতে দিন...',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              )
                  : ListView.builder(
                reverse: true,
                itemCount: _lastValues.length,
                itemBuilder: (context, index) {
                  final v = _lastValues[_lastValues.length - 1 - index];
                  return Row(
                    children: [
                      Text(
                        '#${index + 1}'.padLeft(3, '0'),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (v.clamp(0, 100)) / 100.0,
                          backgroundColor: Colors.white10,
                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                            Colors.cyanAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 52,
                        child: Text(
                          v.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.cyanAccent,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gauge-এর CustomPainter
class _GaugePainter extends CustomPainter {
  final double value; // 0.0 - 1.0

  _GaugePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 14.0;
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 20;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      math.pi * 0.75,
      math.pi * 1.5,
      false,
      bgPaint,
    );

    // Value arc
    final gradient = SweepGradient(
      startAngle: math.pi * 0.75,
      endAngle: math.pi * (0.75 + 1.5 * value),
      colors: const [
        Colors.greenAccent,
        Colors.yellowAccent,
        Colors.deepOrangeAccent,
        Colors.redAccent,
      ],
    );

    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      math.pi * 0.75,
      math.pi * 1.5 * value,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.value != value;
}

/// Line chart Painter (Stream data history)
class _ChartPainter extends CustomPainter {
  final List<double> values;

  _ChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B1120), Color(0xFF020617)],
      ).createShader(Offset.zero & size);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(16),
      ),
      bgPaint,
    );

    if (values.isEmpty) return;

    final path = Path();
    final maxLen = values.length;
    final widthStep = size.width / math.max(maxLen - 1, 1);

    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final range = (maxVal - minVal).abs() < 1e-3 ? 1 : (maxVal - minVal);

    for (int i = 0; i < maxLen; i++) {
      final x = i * widthStep;
      final normalized = (values[i] - minVal) / range;
      final y = size.height - normalized * (size.height - 10) - 4;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..shader = const LinearGradient(
        colors: [Colors.cyanAccent, Colors.purpleAccent],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) =>
      oldDelegate.values != values;
}