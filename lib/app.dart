// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import 'hive/core/di/service_locator.dart';
// import 'hive/core/theme/app_theme.dart';
// import 'hive/logic/bloc/task_bloc.dart';
// import 'hive/logic/bloc/task_event.dart';
// import 'hive/logic/cubit/theme_cubit.dart';
// import 'hive/presentation/router/app_router.dart';
//
// /// ═══════════════════════════════════════════════
// /// মূল App Widget
// /// BlocProvider দিয়ে BLoC/Cubit সরবরাহ করা হচ্ছে
// /// ═══════════════════════════════════════════════
// class TaskifyApp extends StatelessWidget {
//   const TaskifyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         // ✅ TaskBloc — GetIt থেকে আনা হচ্ছে
//         BlocProvider<TaskBloc>(
//           create: (_) => sl<TaskBloc>()..add(LoadTasks()),
//         ),
//         // ✅ ThemeCubit — GetIt থেকে আনা হচ্ছে
//         BlocProvider<ThemeCubit>(
//           create: (_) => sl<ThemeCubit>(),
//         ),
//       ],
//       child: BlocBuilder<ThemeCubit, ThemeMode>(
//         builder: (context, themeMode) {
//           return MaterialApp(
//             title: 'Taskify',
//             debugShowCheckedModeBanner: false,
//             theme: AppTheme.lightTheme,
//             darkTheme: AppTheme.darkTheme,
//             themeMode: themeMode,
//             onGenerateRoute: AppRouter.onGenerateRoute,
//             initialRoute: AppRouter.main,
//           );
//         },
//       ),
//     );
//   }
// }