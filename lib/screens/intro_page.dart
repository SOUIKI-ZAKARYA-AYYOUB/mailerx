import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/bloc/intro/intro_cubit.dart';
import 'package:mailerx/screens/landing_page.dart';
import 'package:mailerx/widgets/intro_logo.dart';
import 'package:mailerx/widgets/intro_title.dart';

class IntroPage extends StatelessWidget {
  const IntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => IntroCubit()..start(),
      child: const _IntroView(),
    );
  }
}

class _IntroView extends StatelessWidget {
  const _IntroView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IntroCubit, IntroState>(
      listenWhen: (prev, curr) => !prev.shouldNavigate && curr.shouldNavigate,
      listener: (context, state) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => LandingPage(index: 0),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFF1E2A36),
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedOpacity(
                    opacity: state.logoOpacity,
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOut,
                    child: const IntroLogo(),
                  ),
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    opacity: state.titleOpacity,
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOut,
                    child: const IntroTitle(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
