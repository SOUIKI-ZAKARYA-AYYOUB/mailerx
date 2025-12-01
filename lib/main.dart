import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/intro_page.dart';
import 'utils/app_theme.dart';
import 'services/auth_service.dart';
import 'email_provider.dart';
import 'services/email_service.dart';

void main() {
  runApp(const MailerXApp());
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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MailerX',
        theme: AppTheme.light,
        home: const IntroPage(),
      ),
    );
  }
}
