import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'presentation/screens/intro_page.dart';
import 'presentation/themes/app_theme.dart';
import 'services/auth_service.dart';
import 'email_provider.dart';
import 'logic/cubits/theme/theme_cubit.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: const MailerXApp(),
    ),
  );
}

class MailerXApp extends StatelessWidget {
  const MailerXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => EmailProvider()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'MailerX',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark, 
            themeMode: themeMode,
            home: const IntroPage(),
          );
        },
      ),
    );
  }
}
