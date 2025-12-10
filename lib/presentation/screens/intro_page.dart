import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'landing_page.dart';
import 'inbox_page.dart';
import '../../logic/services/auth_service.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/landing_page/intro_logo.dart';
import '../widgets/landing_page/intro_title.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _logoOpacity;
  late Animation<double> _titleOpacity;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      _navigateBasedOnAuth();
    });
  }

  void _navigateBasedOnAuth() {
    final authService = context.read<AuthService>();
    () async {
      await authService.ensureInitialized();
      if (!mounted) return;

      final isAuthed = authService.isAuthenticated;
      if (isAuthed) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const InboxPage(),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const LandingPage(index: 0),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      }
    }();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 640;
            final topPadding = isCompact ? 16.0 : 32.0;
            final spacing = isCompact ? 16.0 : 24.0;
            final taglineSpacing = isCompact ? 8.0 : 12.0;
            final taglineSize = isCompact ? 13.0 : 14.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: topPadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _logoOpacity,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _logoOpacity.value,
                            child: const IntroLogo(),
                          );
                        },
                      ),
                      SizedBox(height: spacing),
                      AnimatedBuilder(
                        animation: _titleOpacity,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _titleOpacity.value,
                            child: const IntroTitle(),
                          );
                        },
                      ),
                      SizedBox(height: taglineSpacing),
                      AnimatedBuilder(
                        animation: _titleOpacity,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _titleOpacity.value * 0.7,
                            child: Text(
                              l10n.appTagline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: taglineSize,
                                color: Colors.grey,
                                letterSpacing: 0.5,
                                height: 1.4,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
