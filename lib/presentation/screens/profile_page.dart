import 'package:flutter/material.dart';
import 'package:mailerx/presentation/screens/subscription_plan_page.dart';
import 'package:provider/provider.dart';

import 'auth_page.dart';
import '../../services/auth_service.dart';
import '../widgets/header/header_widget.dart';

import '../widgets/profile/profile_header.dart';
import '../widgets/profile/language_dropdown.dart';
import '../widgets/profile/tools_summary_card.dart';
import '../widgets/profile/subscribe_card.dart';
import '../widgets/profile/logout_button.dart';

class ProfilePage extends StatefulWidget {
  final String username;
  final String email;
  final String imgPath;

  final int translationGenerations;
  final int replyGenerations;
  final int summaryGenerations;

  const ProfilePage({
    super.key,
    required this.username,
    required this.email,
    this.imgPath = 'assets/images/profile.png',
    this.translationGenerations = 10,
    this.replyGenerations = 10,
    this.summaryGenerations = 10,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _selectedLanguage = 'English';

  final List<String> _supportedLanguages = const [
    'English',
    'French',
    'Arabic',
  ];

  Future<void> _handleLogout() async {
    final authService = context.read<AuthService>();
    await authService.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(context: context, showBackArrow: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  ProfileHeader(
                    username: widget.username,
                    email: widget.email,
                    imgPath: widget.imgPath,
                  ),
                  const SizedBox(height: 32),
                  LanguageDropdown(
                    selectedLanguage: _selectedLanguage,
                    languages: _supportedLanguages,
                    onChanged: (lang) {
                      setState(() => _selectedLanguage = lang);
                      // later: connect to localization cubit
                    },
                  ),
                  const SizedBox(height: 24),
                  ToolsSummaryCard(
                    translationGenerations: widget.translationGenerations,
                    replyGenerations: widget.replyGenerations,
                    summaryGenerations: widget.summaryGenerations,
                  ),
                  const SizedBox(height: 24),
                  SubscribeCard(
                    onSubscribe: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => SubscriptionPlanPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: LogoutButton(onLogout: _handleLogout),
            ),
          ],
        ),
      ),
    );
  }
}
