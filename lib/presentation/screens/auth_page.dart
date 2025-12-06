import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'inbox_page.dart';
import 'landing_page.dart';
import '../../logic/services/auth_service.dart';
import '../../l10n/app_localizations.dart';
import '../../logic/cubits/auth/auth_cubit.dart';
import '../../logic/cubits/user/user_cubit.dart';
import '../widgets/landing_page/google_sign_in_button.dart';
import '../widgets/landing_page/intro_logo.dart';
import '../widgets/landing_page/intro_title.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  Future<void> _handleAuthSuccess() async {
    final authService = context.read<AuthService>();
    final userCubit = context.read<UserCubit>();
    final l10n = AppLocalizations.of(context);

    final email = authService.email;
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.signInFailed)));
      return;
    }
    final name = authService.displayName ?? 'User';
    await userCubit.loadOrCreate(name: name, email: email);

    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const InboxPage()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) async {
            if (state.status == AuthStatus.success) {
              await _handleAuthSuccess();
            } else if (state.status == AuthStatus.failure &&
                state.error != null) {
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error!)));
            }
          },
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.loading;
            return Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const IntroLogo(),
                      const SizedBox(height: 24),
                      const IntroTitle(),
                      const SizedBox(height: 12),
                      Text(
                        l10n.appTagline,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 48),
                      GoogleSignInButton(
                        isLoading: isLoading,
                        onPressed: isLoading
                            ? null
                            : () =>
                                  context.read<AuthCubit>().signInWithGoogle(),
                        label: l10n.signinGoogle,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const LandingPage(index: 3),
                        ),
                      );
                    },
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
