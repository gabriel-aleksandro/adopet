import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_colors.dart';
import 'bloc/animal/animal_bloc.dart';
import 'bloc/animal/animal_event.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'data/providers/animal_data_provider.dart';
import 'data/providers/auth_data_provider.dart';
import 'data/providers/request_data_provider.dart';
import 'firebase_options.dart';
import 'presentation/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AdoPetApp());
}

class AdoPetApp extends StatelessWidget {
  const AdoPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthDataProvider()),
        RepositoryProvider(create: (_) => AnimalDataProvider()),
        RepositoryProvider(create: (_) => RequestDataProvider()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authDataProvider: context.read<AuthDataProvider>(),
            )..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (context) => AnimalBloc(
              dataProvider: context.read<AnimalDataProvider>(),
            )..add(const AnimalSubscriptionRequested()),
          ),
        ],
        child: MaterialApp(
          title: 'AdoPet',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.primary),
            appBarTheme: const AppBarTheme(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            ),
          ),
          home: const MainShell(),
        ),
      ),
    );
  }
}
