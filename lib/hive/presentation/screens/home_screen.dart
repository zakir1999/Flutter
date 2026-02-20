import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../logic/bloc/task_bloc.dart';
import '../../logic/bloc/task_event.dart';
import '../../logic/bloc/task_state.dart';
import '../../logic/cubit/theme_cubit.dart';
import '../router/app_router.dart';
import '../widgets/empty_widget.dart';
import '../widgets/summary_card.dart';
import '../widgets/task_card.dart';

/// ═══════════════════════════════════════════════
/// Home Screen — Tasks List + Filters + Search
/// ═══════════════════════════════════════════════
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                // ── Header ──
                SliverToBoxAdapter(child: _buildHeader(context)),

                // ── Summary Cards ──
                SliverToBoxAdapter(child: _buildSummary(context, state)),

                // ── Search Bar ──
                SliverToBoxAdapter(child: _buildSearchBar(context)),

                // ── Category Filter ──
                SliverToBoxAdapter(child: _buildCategoryFilter(context, state)),

                // ── Status Filter ──
                SliverToBoxAdapter(child: _buildStatusFilter(context, state)),

                // ── Task List ──
                if (state.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.filteredTasks.isEmpty)
                  const SliverFillRemaining(
                    child: EmptyWidget(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final task = state.filteredTasks[index];
                          return TaskCard(
                            task: task,
                            onToggle: () {
                              context
                                  .read<TaskBloc>()
                                  .add(ToggleTaskComplete(task.id));
                            },
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRouter.taskDetail,
                                arguments: task,
                              );
                            },
                            onDelete: () {
                              context
                                  .read<TaskBloc>()
                                  .add(DeleteTask(task.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Task deleted'),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      context
                                          .read<TaskBloc>()
                                          .add(AddTask(task));
                                    },
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount: state.filteredTasks.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),

      // ── FAB ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRouter.addTask),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ),
    );
  }

  // ═══════════════════════════════════
  // 🏠 Header — Greeting + Theme Toggle
  // ═══════════════════════════════════
  Widget _buildHeader(BuildContext context) {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetIcon;

    if (hour < 12) {
      greeting = 'Good Morning';
      greetIcon = Icons.wb_sunny_rounded;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      greetIcon = Icons.wb_cloudy_rounded;
    } else {
      greeting = 'Good Evening';
      greetIcon = Icons.nights_stay_rounded;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(greetIcon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Let's be productive today!",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              context.watch<ThemeCubit>().isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════
  // 📊 Summary Cards
  // ═══════════════════════════════════
  Widget _buildSummary(BuildContext context, TaskState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: SummaryCard(
              title: 'Total',
              count: state.totalCount,
              icon: Icons.list_alt_rounded,
              color: const Color(0xFF5B67CA),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SummaryCard(
              title: 'Done',
              count: state.completedCount,
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SummaryCard(
              title: 'Pending',
              count: state.pendingCount,
              icon: Icons.pending_actions_rounded,
              color: const Color(0xFFFF9800),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════
  // 🔍 Search Bar
  // ═══════════════════════════════════
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: TextField(
        onChanged: (value) {
          context.read<TaskBloc>().add(SearchTasks(value));
        },
        decoration: InputDecoration(
          hintText: 'Search tasks...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: const Icon(Icons.tune_rounded),
          hintStyle: TextStyle(color: Colors.grey.shade400),
        ),
      ),
    );
  }

  // ═══════════════════════════════════
  // 🏷️ Category Filter Chips
  // ═══════════════════════════════════
  Widget _buildCategoryFilter(BuildContext context, TaskState state) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        children: [
          // "All" chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('All'),
              selected: state.selectedCategory == null,
              onSelected: (_) {
                context
                    .read<TaskBloc>()
                    .add(const ChangeCategoryFilter(null));
              },
              selectedColor:
              Theme.of(context).primaryColor.withOpacity(0.2),
              checkmarkColor: Theme.of(context).primaryColor,
            ),
          ),
          // Category chips
          ...AppCategories.all.map((category) {
            final isSelected = state.selectedCategory == category;
            final color = CategoryColors.getColor(category);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (_) {
                  context.read<TaskBloc>().add(
                    ChangeCategoryFilter(isSelected ? null : category),
                  );
                },
                avatar: Icon(
                  CategoryIcons.getIcon(category),
                  size: 16,
                  color: isSelected ? color : Colors.grey,
                ),
                selectedColor: color.withOpacity(0.2),
                checkmarkColor: color,
              ),
            );
          }),
        ],
      ),
    );
  }

  // ═══════════════════════════════════
  // 📋 Status Filter (All / Pending / Completed)
  // ═══════════════════════════════════
  Widget _buildStatusFilter(BuildContext context, TaskState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: TaskStatusFilter.values.map((filter) {
          final isSelected = state.statusFilter == filter;
          final label = switch (filter) {
            TaskStatusFilter.all => 'All',
            TaskStatusFilter.pending => 'Pending',
            TaskStatusFilter.completed => 'Completed',
          };
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
              selected: isSelected,
              onSelected: (_) {
                context.read<TaskBloc>().add(ChangeStatusFilter(filter));
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}