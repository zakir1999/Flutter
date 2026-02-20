import 'package:equatable/equatable.dart';
import '../../data/models/task_model.dart';

/// ═══════════════════════════════════════════════
/// BLoC Events — UI থেকে BLoC এ পাঠানো হয়
/// ═══════════════════════════════════════════════

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

/// সব task load করো
class LoadTasks extends TaskEvent {}

/// নতুন task যোগ করো
class AddTask extends TaskEvent {
  final TaskModel task;
  const AddTask(this.task);

  @override
  List<Object?> get props => [task];
}

/// task আপডেট করো
class UpdateTask extends TaskEvent {
  final TaskModel task;
  const UpdateTask(this.task);

  @override
  List<Object?> get props => [task];
}

/// task মুছে ফেলো
class DeleteTask extends TaskEvent {
  final String id;
  const DeleteTask(this.id);

  @override
  List<Object?> get props => [id];
}

/// task complete/incomplete toggle করো
class ToggleTaskComplete extends TaskEvent {
  final String id;
  const ToggleTaskComplete(this.id);

  @override
  List<Object?> get props => [id];
}

/// Status filter পরিবর্তন করো (All / Pending / Completed)
class ChangeStatusFilter extends TaskEvent {
  final TaskStatusFilter filter;
  const ChangeStatusFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Category filter পরিবর্তন করো
class ChangeCategoryFilter extends TaskEvent {
  final String? category; // null = সব category
  const ChangeCategoryFilter(this.category);

  @override
  List<Object?> get props => [category];
}

/// Search query পরিবর্তন করো
class SearchTasks extends TaskEvent {
  final String query;
  const SearchTasks(this.query);

  @override
  List<Object?> get props => [query];
}

// ── Filter Enum ──
enum TaskStatusFilter { all, pending, completed }