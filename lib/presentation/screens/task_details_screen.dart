import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/task_model.dart';
import '../../logic/bloc/task_bloc.dart';
import '../../logic/bloc/task_event.dart';
import '../../logic/bloc/task_state.dart';
import '../router/app_router.dart';
import '../widgets/priority_badge.dart';

/// ═══════════════════════════════════════════════
/// Task Detail Screen — একটা task এর সব তথ্য দেখায়
/// ═══════════════════════════════════════════════
class TaskDetailScreen extends StatelessWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = CategoryColors.getColor(task.category);

    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        // state থেকে latest task নিন (toggle/update হলে বদলাবে)
        final currentTask = state.allTasks.firstWhere(
              (t) => t.id == task.id,
          orElse: () => task,
        );

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // ── Gradient Header ──
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: categoryColor,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Colors.white),
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRouter.editTask,
                        arguments: currentTask,
                      );
                    },
                  ),
                  IconButton(
                    icon:
                    const Icon(Icons.delete_rounded, color: Colors.white),
                    onPressed: () => _showDeleteDialog(context, currentTask),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          categoryColor,
                          categoryColor.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Icon(
                            CategoryIcons.getIcon(currentTask.category),
                            size: 50,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentTask.category,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Content ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + Status
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              currentTask.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: currentTask.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          PriorityBadge(priority: currentTask.priority),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Description
                      if (currentTask.description != null &&
                          currentTask.description!.isNotEmpty) ...[
                        _buildInfoSection(
                          theme,
                          icon: Icons.notes_rounded,
                          title: 'Description',
                          child: Text(
                            currentTask.description!,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Due Date
                      if (currentTask.dueDate != null) ...[
                        _buildInfoSection(
                          theme,
                          icon: Icons.event_rounded,
                          title: 'Due Date',
                          child: Row(
                            children: [
                              Text(
                                DateFormat('EEEE, MMM dd, yyyy')
                                    .format(currentTask.dueDate!),
                                style: TextStyle(
                                  fontSize: 15,
                                  color: currentTask.isOverdue
                                      ? Colors.red
                                      : null,
                                  fontWeight: currentTask.isOverdue
                                      ? FontWeight.w600
                                      : null,
                                ),
                              ),
                              if (currentTask.isOverdue) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'OVERDUE',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Created At
                      _buildInfoSection(
                        theme,
                        icon: Icons.access_time_rounded,
                        title: 'Created',
                        child: Text(
                          DateFormat('MMM dd, yyyy – hh:mm a')
                              .format(currentTask.createdAt),
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),

                      if (currentTask.completedAt != null) ...[
                        const SizedBox(height: 20),
                        _buildInfoSection(
                          theme,
                          icon: Icons.check_circle_rounded,
                          title: 'Completed',
                          child: Text(
                            DateFormat('MMM dd, yyyy – hh:mm a')
                                .format(currentTask.completedAt!),
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 40),

                      // Toggle Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context
                                .read<TaskBloc>()
                                .add(ToggleTaskComplete(currentTask.id));
                          },
                          icon: Icon(
                            currentTask.isCompleted
                                ? Icons.undo_rounded
                                : Icons.check_rounded,
                          ),
                          label: Text(
                            currentTask.isCompleted
                                ? 'Mark as Incomplete'
                                : 'Mark as Complete',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentTask.isCompleted
                                ? Colors.orange
                                : Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoSection(
      ThemeData theme, {
        required IconData icon,
        required String title,
        required Widget child,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: theme.primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: child,
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context, TaskModel task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTask(task.id));
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}