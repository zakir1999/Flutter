import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../../logic/bloc/task_bloc.dart';
import '../../logic/cubit/theme_cubit.dart';
import '../constants/app_constants.dart';

/// ═══════════════════════════════════════════════
/// GetIt — Dependency Injection Container
///
/// এখানে সব dependency register করা হচ্ছে
/// যাতে যেকোনো জায়গা থেকে sl<Type>() দিয়ে পাওয়া যায়
/// ═══════════════════════════════════════════════

final sl = GetIt.instance;

void setupServiceLocator() {
  // ═══════════════════════════════════
  // 📦 Hive Boxes
  // ═══════════════════════════════════
  sl.registerSingleton<Box<TaskModel>>(
    Hive.box<TaskModel>(HiveBoxes.tasks),
  );
  sl.registerSingleton<Box>(
    Hive.box(HiveBoxes.settings),
  );

  // ═══════════════════════════════════
  // 🗄️ Repositories
  // ═══════════════════════════════════
  sl.registerLazySingleton<TaskRepository>(
        () => TaskRepository(sl<Box<TaskModel>>()),
  );

  // ═══════════════════════════════════
  // 🧠 BLoC / Cubit
  // ═══════════════════════════════════
  sl.registerFactory<TaskBloc>(
        () => TaskBloc(sl<TaskRepository>()),
  );

  sl.registerLazySingleton<ThemeCubit>(
        () => ThemeCubit(sl<Box>()),
  );
}