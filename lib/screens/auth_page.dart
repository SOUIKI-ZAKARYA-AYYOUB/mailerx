import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/screens/inbox_page.dart';
import 'package:mailerx/screens/landing_page.dart';
import 'package:mailerx/bloc/auth/auth_cubit.dart';
import 'package:mailerx/widgets/intro_logo.dart';
import 'package:mailerx/widgets/intro_title.dart';
import 'package:mailerx/widgets/google_sign_in_button.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: const _AuthView(),
    );
  }
}

class _AuthView extends StatelessWidget {
  const _AuthView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const IntroLogo(),
                  const SizedBox(height: 12),
                  const IntroTitle(),
                  const SizedBox(height: 60),

                  BlocConsumer<AuthCubit, AuthState>(
                    listenWhen: (prev, curr) =>
                        prev.status != curr.status,
                    listener: (context, state) {
                      if (state.status == AuthStatus.success) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const InboxPage(
                              username: 'Souiki Zakarya Ayyoub',
                              email: 'ayoubsouiki@gmail.com',
                            ),
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      final isLoading =
                          state.status == AuthStatus.loading;

                      return GoogleSignInButton(
                        isLoading: isLoading,
                        onPressed: () => context
                            .read<AuthCubit>()
                            .signInWithGoogle(),
                      );
                    },
                  ),
                ],
              ),
            ),

            Positioned(
              top: 40,
              left: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LandingPage(index: 3),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
