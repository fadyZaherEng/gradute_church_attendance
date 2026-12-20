import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'blocs/admin/admin_bloc.dart';
import 'blocs/attendance/attendance_bloc.dart';
import 'blocs/locale/locale_cubit.dart';
import 'blocs/meeting/meeting_bloc.dart';
import 'blocs/member/member_bloc.dart';
import 'blocs/theme/theme_cubit.dart';
import 'firebase_options.dart';
import 'l10n/l10n_extension.dart';
import 'screens/splash_screen.dart';
import 'services/hive_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('en', null);
  await HiveService.init();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocaleCubit()),
        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(create: (context) => MemberBloc()),
        BlocProvider(create: (context) => MeetingBloc()),
        BlocProvider(create: (context) => AttendanceBloc()),
        BlocProvider(create: (context) => AdminBloc()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp(
                onGenerateTitle: (context) => context.l10n.appTitle,
                debugShowCheckedModeBanner: false,
                locale: locale,
                themeMode: themeMode,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                home: const SplashScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
