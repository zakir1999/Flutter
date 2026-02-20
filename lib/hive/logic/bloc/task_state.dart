import 'package:equatable/equatable.dart';
import '../../data/models/task_model.dart';
import 'task_event.dart';

/// ═══════════════════════════════════════════════
/// BLoC State — UI এই state দেখে নিজেকে build করে
/// ═══════════════════════════════════════════════

class TaskState extends Equatable {
  final List<TaskModel> allTasks;
  final List<TaskModel> filteredTasks;
  final TaskStatusFilter statusFilter;
  final String? selectedCategory;
  final String searchQuery;
  final bool isLoading;
  final String? successMessage;
  final String? errorMessage;

  const TaskState({
    this.allTasks = const [],
    this.filteredTasks = const [],
    this.statusFilter = TaskStatusFilter.all,
    this.selectedCategory,
    this.searchQuery = '',
    this.isLoading = true,
    this.successMessage,
    this.errorMessage,
  });

  // ── Computed Properties ──
  int get totalCount => allTasks.length;
  int get completedCount => allTasks.where((t) => t.isCompleted).length;
  int get pendingCount => allTasks.where((t) => !t.isCompleted).length;
  int get overdueCount => allTasks.where((t) => t.isOverdue).length;

  double get completionRate =>
      totalCount > 0 ? completedCount / totalCount : 0;

  // ── copyWith ──
  TaskState copyWith({
    List<TaskModel>? allTasks,
    List<TaskModel>? filteredTasks,
    TaskStatusFilter? statusFilter,
    String? selectedCategory,
    String? searchQuery,
    bool? isLoading,
    String? successMessage,
    String? errorMessage,
    bool clearCategory = false,
    bool clearSuccess = false,
    bool clearError = false,
  }) {
    return TaskState(
      allTasks: allTasks ?? this.allTasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      statusFilter: statusFilter ?? this.statusFilter,
      selectedCategory:
      clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      successMessage:
      clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    allTasks,
    filteredTasks,
    statusFilter,
    selectedCategory,
    searchQuery,
    isLoading,
    successMessage,
    errorMessage,
  ];
}