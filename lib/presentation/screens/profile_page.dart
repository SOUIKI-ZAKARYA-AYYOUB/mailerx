import 'package:flutter/material.dart';
import 'package:mailerx/presentation/screens/subscription_plan_page.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_page.dart';
import '../../logic/services/auth_service.dart';
import '../widgets/header/header_widget.dart';

import '../widgets/profile/profile_header.dart';
import '../widgets/profile/language_dropdown.dart';
import '../widgets/profile/tools_summary_card.dart';
import '../widgets/profile/subscribe_card.dart';
import '../widgets/profile/logout_button.dart';
import '../../locale/locale_provider.dart';
import '../../logic/cubits/user/user_cubit.dart';
import '../../logic/cubits/user/user_state.dart';
import '../../data/models/local_user.dart';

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
  bool _isLoggingOut = false;

  final List<String> _supportedLanguages = const [
    'English',
    'French',
    'Arabic',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureUserLoaded();
    final locale = context.read<LocaleProvider>().locale;
    final lang = _languageFromLocale(locale);
    if (lang != _selectedLanguage) {
      _selectedLanguage = lang;
    }
  }

  String _languageFromLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'fr':
        return 'French';
      case 'ar':
        return 'Arabic';
      default:
        return 'English';
    }
  }

  Future<void> _ensureUserLoaded() async {
    final authService = context.read<AuthService>();
    final userCubit = context.read<UserCubit>();
    final email = authService.email;
    if (email == null || email.isEmpty) return;
    final name = authService.displayName ?? 'User';
    await userCubit.loadOrCreate(name: name, email: email);
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      final authService = context.read<AuthService>();
      await authService.signOut();

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthPage()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<UserCubit, UserState>(
          builder: (context, userState) {
            LocalUser? user;
            int remaining = 0;
            if (userState is UserLoaded) {
              user = userState.user;
              remaining = userState.remainingAi;
            }
            return Column(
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
                          context.read<LocaleProvider>().setLanguage(lang);
                        },
                      ),
                      const SizedBox(height: 24),
                      ToolsSummaryCard(
                        translationGenerations:
                            user?.translationLimit ??
                            widget.translationGenerations,
                        replyGenerations:
                            user?.replyLimit ?? widget.replyGenerations,
                        summaryGenerations:
                            user?.summaryLimit ?? widget.summaryGenerations,
                        aiLimit: user?.aiLimit ?? 30,
                        aiUsed: user?.aiUsed ?? 0,
                        remaining: remaining,
                        translateUsed: user?.translationUsed ?? 0,
                        replyUsed: user?.replyUsed ?? 0,
                        summaryUsed: user?.summaryUsed ?? 0,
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
                  child: LogoutButton(
                    onLogout: _handleLogout,
                    isLoading: _isLoggingOut,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
