import 'package:flutter/material.dart';
import 'package:mailerx/logic/cubits/landing/landing_cubit.dart';

class LandingPageContent extends StatelessWidget {
  final LandingPageData page;
  final String? localizedTitle;
  final String? localizedDescription;

  const LandingPageContent({
    super.key,
    required this.page,
    this.localizedTitle,
    this.localizedDescription,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isShort = constraints.maxHeight < 620;
        final isNarrow = constraints.maxWidth < 360;
        final imageHeight =
            (constraints.maxHeight * 0.35).clamp(200.0, 320.0).toDouble();
        final titleSize =
            (constraints.maxWidth * 0.08).clamp(22.0, 30.0).toDouble();
        final descriptionSize =
            (constraints.maxWidth * 0.045).clamp(14.0, 16.0).toDouble();
        final topSpacing = isShort ? 12.0 : 20.0;
        final betweenSpacing = isShort ? 24.0 : 32.0;
        final bottomSpacing = isShort ? 12.0 : 16.0;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? 16 : 24,
            vertical: topSpacing,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: topSpacing),
                  Image.asset(page.image, height: imageHeight),
                  SizedBox(height: betweenSpacing),
                  Text(
                    localizedTitle ?? page.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: bottomSpacing),
                  Text(
                    localizedDescription ?? page.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: descriptionSize,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: bottomSpacing),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
