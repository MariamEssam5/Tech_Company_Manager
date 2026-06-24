import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_company_manager/core/theme/theme_cubit.dart';
import 'core/di/module.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/employees/presentation/bloc/employee_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  setupDependencies();

  runApp(const TechCompanyApp());
}

class TechCompanyApp extends StatelessWidget {
  const TechCompanyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<EmployeeCubit>()..loadEmployees(),
        ),
        BlocProvider(create: (context) => getIt<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Tech Company Portal',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF0D7A81),
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF0D7A81),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            themeMode: themeMode,
            home: const LoginScreen(),
          );
        },
      ),
    );
  }
}
