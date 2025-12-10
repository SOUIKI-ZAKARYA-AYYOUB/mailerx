import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/presentation/screens/auth_page.dart';
import 'package:mailerx/logic/cubits/landing/landing_cubit.dart';
import 'package:mailerx/presentation/widgets/landing_page/landing_page_content.dart';
import 'package:mailerx/presentation/widgets/landing_page/landing_dots.dart';
import 'package:mailerx/presentation/widgets/landing_page/landing_next_button.dart';
import '../../l10n/app_localizations.dart';

class LandingPage extends StatelessWidget {
  final int index;

  const LandingPage({super.key, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LandingCubit()..load(index),
      child: _LandingView(initialIndex: index),
    );
  }
}

class _LandingView extends StatefulWidget {
  final int initialIndex;

  const _LandingView({required this.initialIndex});

  @override
  State<_LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<_LandingView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleNext(BuildContext context, LandingState state) {
    final isLastPage = state.currentPage == state.pages.length - 1;

    if (!isLastPage) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AuthPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: BlocBuilder<LandingCubit, LandingState>(
          builder: (context, state) {
            if (state.pages.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            final isLastPage = state.currentPage == state.pages.length - 1;

            return LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxHeight < 700;
                final topSpacing = isCompact ? 8.0 : 20.0;
                final bottomPadding = isCompact ? 12.0 : 20.0;
                final betweenSpacing = isCompact ? 12.0 : 20.0;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(height: topSpacing),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged:
                            context.read<LandingCubit>().onPageChanged,
                        itemCount: state.pages.length,
                        itemBuilder: (_, index) => LandingPageContent(
                          page: state.pages[index],
                          localizedTitle:
                              index < l10n.landingTitles.length
                                  ? l10n.landingTitles[index]
                                  : null,
                          localizedDescription:
                              index < l10n.landingDescriptions.length
                                  ? l10n.landingDescriptions[index]
                                  : null,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: bottomPadding),
                      child: Column(
                        children: [
                          LandingDots(
                            count: state.pages.length,
                            currentIndex: state.currentPage,
                          ),
                          SizedBox(height: betweenSpacing),
                          LandingNextButton(
                            isLastPage: isLastPage,
                            onPressed: () => _handleNext(context, state),
                            nextLabel: l10n.next,
                            getStartedLabel: l10n.getStarted,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
