import 'package:flutter/material.dart';
import './screens/intro_page.dart';
import './utils/app_theme.dart';

void main() {
  runApp(const MailerXApp());
}

class MailerXApp extends StatelessWidget {
  const MailerXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MailerX',
      theme: AppTheme.light,
      home: const IntroPage(),
    );
  }
}
