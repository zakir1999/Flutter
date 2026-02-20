import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../logic/bloc/task_bloc.dart';
import '../../logic/bloc/task_state.dart';

/// ═══════════════════════════════════════════════
/// Stats Screen — পরিসংখ্যান দেখায়
/// ═══════════════════════════════════════════════
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state.allTasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart_rounded,
                        size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'No data yet',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add some tasks to see statistics',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title ──
                  Text(
                    'Statistics',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Your productivity overview',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),

                  const SizedBox(height: 32),

                  // ── Completion Circle ──
                  _buildCompletionCircle(context, state),

                  const SizedBox(height: 32),

                  // ── Quick Stats Row ──
                  _buildQuickStats(state),

                  const SizedBox(height: 32),

                  // ── Category Breakdown ──
                  Text(
                    'By Category',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryBreakdown(context, state),

                  const SizedBox(height: 32),

                  // ── Priority Breakdown ──
                  Text(
                    'By Priority',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPriorityBreakdown(context, state),

                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ═══════════════════════════════════
  // 🟢 Completion Circle
  // ═══════════════════════════════════
  Widget _buildCompletionCircle(BuildContext context, TaskState state) {
    final rate = state.completionRate;
    final percentage = (rate * 100).toInt();
    final theme = Theme.of(context);

    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: CircularProgressIndicator(
                      value: rate,
                      strokeWidth: 14,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        percentage >= 70
                            ? Colors.green
                            : percentage >= 40
                            ? Colors.orange
                            : theme.primaryColor,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$percentage%',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Completed',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              percentage >= 70
                  ? '🎉 Great progress!'
                  : percentage >= 40
                  ? '💪 Keep going!'
                  : '🚀 Let\'s get started!',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════
  // 📊 Quick Stats Row
  // ═══════════════════════════════════
  Widget _buildQuickStats(TaskState state) {
    return Row(
      children: [
        _buildStatBox('Overdue', state.overdueCount, Colors.red),
        const SizedBox(width: 12),
        _buildStatBox('Pending', state.pendingCount, Colors.orange),
        const SizedBox(width: 12),
        _buildStatBox('Done', state.completedCount, Colors.green),
      ],
    );
  }

  Widget _buildStatBox(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════
  // 🏷️ Category Breakdown
  // ═══════════════════════════════════
  Widget _buildCategoryBreakdown(BuildContext context, TaskState state) {
    final categories = <String, Map<String, int>>{};
    for (final task in state.allTasks) {
      categories.putIfAbsent(task.category, () => {'total': 0, 'done': 0});
      categories[task.category]!['total'] =
          categories[task.category]!['total']! + 1;
      if (task.isCompleted) {
        categories[task.category]!['done'] =
            categories[task.category]!['done']! + 1;
      }
    }

    return Column(
      children: categories.entries.map((entry) {
        final color = CategoryColors.getColor(entry.key);
        final total = entry.value['total']!;
        final done = entry.value['done']!;
        final rate = total > 0 ? done / total : 0.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(CategoryIcons.getIcon(entry.key),
                      color: color, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(entry.key)),
                  Text(
                    '$done / $total',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: rate,
                  minHeight: 8,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ═══════════════════════════════════
  // 🔴🟠🟢 Priority Breakdown
  // ═══════════════════════════════════
  Widget _buildPriorityBreakdown(BuildContext context, TaskState state) {
    final priorities = {
      Priority.high: {
        'label': 'High',
        'color': PriorityColors.high,
        'count': state.allTasks.where((t) => t.priority == Priority.high).length,
      },
      Priority.medium: {
        'label': 'Medium',
        'color': PriorityColors.medium,
        'count':
        state.allTasks.where((t) => t.priority == Priority.medium).length,
      },
      Priority.low: {
        'label': 'Low',
        'color': PriorityColors.low,
        'count': state.allTasks.where((t) => t.priority == Priority.low).length,
      },
    };

    return Row(
      children: priorities.entries.map((entry) {
        final label = entry.value['label'] as String;
        final color = entry.value['color'] as Color;
        final count = entry.value['count'] as int;

        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}