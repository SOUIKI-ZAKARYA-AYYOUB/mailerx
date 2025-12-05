import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:mailerx/logic/cubits/theme/theme_cubit.dart";
import 'package:mailerx/presentation/themes/app_theme.dart';

Widget buildHeader({
  required BuildContext context,
  bool showBackArrow = true,
}) {
  const bgColor = AppTheme.headerColor;
  const textColor = Colors.white;
  const accentColor = Color(0xFF4BC6FB);

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    color: bgColor,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: showBackArrow ? () => Navigator.of(context).pop() : null,
          icon: Icon(
            Icons.arrow_back,
            color: showBackArrow ? textColor : Colors.transparent,
            size: 30,
          ),
        ),

        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              "assets/images/mailerx_logo.png",
              height: 40,
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: "Mailer"),
                  TextSpan(
                    text: " X",
                    style: const TextStyle(
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),

        IconButton(
          onPressed: () {
            context.read<ThemeCubit>().toggleTheme();
          },
          icon: Icon(
            Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode,
            size: 24,
            color: accentColor,
          ),
        ),
      ],
    ),
  );
}