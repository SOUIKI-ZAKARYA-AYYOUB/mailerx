import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onProfileTap;
  final String profileImagePath;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onProfileTap,
    this.profileImagePath = "assets/images/profile.png",
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = isDark
        ? colorScheme.surface
        : colorScheme.primary.withOpacity(0.06);

    final borderColor = isDark
        ? Colors.white.withOpacity(0.12)
        : colorScheme.primary.withOpacity(0.25);

    final iconColor = isDark
        ? colorScheme.onSurface.withOpacity(0.7)
        : colorScheme.primary.withOpacity(0.9);

    final hintColor = isDark
        ? colorScheme.onSurface.withOpacity(0.6)
        : Colors.grey.shade600;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.4)
                  : colorScheme.primary.withOpacity(0.15),
              spreadRadius: 1,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(Icons.search, color: iconColor, size: 22),
            const SizedBox(width: 6),
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  hintStyle: TextStyle(
                    color: hintColor,
                    fontSize: 14,
                  ),
                ),
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 14,
                ),
                onChanged: (value) => onSearchChanged(value.toLowerCase()),
              ),
            ),
            GestureDetector(
              onTap: onProfileTap,
              child: CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage(profileImagePath),
                backgroundColor: isDark
                    ? colorScheme.surface
                    : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
