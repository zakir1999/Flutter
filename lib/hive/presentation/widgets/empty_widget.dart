import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════
/// Empty State Widget — যখন কোনো task নেই
/// ═══════════════════════════════════════════════
class EmptyWidget extends StatelessWidget {
  final String? title;
  final String? subtitle;

  const EmptyWidget({super.key, this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Illustration (Icon based) ──
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 60,
                color: Theme.of(context).primaryColor.withOpacity(0.4),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              title ?? 'No tasks found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              subtitle ?? 'Tap the + button to create a new task',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}