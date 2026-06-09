import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/app.dart';
import 'package:rafiq_app/app_bloc_observer.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/cubit/locale/locale_cubit.dart';
import 'package:rafiq_app/core/cubit/theme/theme_cubit.dart';
import 'package:rafiq_app/core/cubit/realtime/realtime_events_cubit.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/routing/app_router.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/guardian/data/services/reminder_bootstrap.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await AppPreferences().init();
  await initDependencies();

  // Schedule exercise reminders on app start (runs once per day per exercise)
  ReminderBootstrap.initReminders();

  runApp(
    EasyLocalization(
      supportedLocales: AppConstants.supportedLocales,
      path: 'assets/lang',
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LocaleCubit()),
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => sl<AuthCubit>()),
          BlocProvider(create: (_) => sl<RealTimeEventsCubit>()),
        ],
        child: MyApp(appRouter: AppRouter()),
      ),
    ),
  );
}
