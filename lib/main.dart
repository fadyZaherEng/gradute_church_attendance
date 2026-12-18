import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'blocs/admin/admin_bloc.dart';
import 'blocs/attendance/attendance_bloc.dart';
import 'blocs/locale/locale_cubit.dart';
import 'blocs/meeting/meeting_bloc.dart';
import 'blocs/member/member_bloc.dart';
import 'l10n/l10n_extension.dart';
import 'screens/splash_screen.dart';
import 'services/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('en', null);
  await HiveService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryBlue = Color(0xFF0D47A1);
  static const Color accentGold = Color(0xFFF5B942);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocaleCubit()),
        BlocProvider(create: (context) => MemberBloc()),
        BlocProvider(create: (context) => MeetingBloc()),
        BlocProvider(create: (context) => AttendanceBloc()),
        BlocProvider(create: (context) => AdminBloc()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            onGenerateTitle: (context) => context.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: primaryBlue,
                primary: primaryBlue,
                secondary: accentGold,
              ),
              useMaterial3: true,
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
