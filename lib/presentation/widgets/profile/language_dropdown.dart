import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class LanguageDropdown extends StatelessWidget {
  final String selectedLanguage;
  final List<String> languages;
  final ValueChanged<String> onChanged;

  const LanguageDropdown({
    super.key,
    required this.selectedLanguage,
    required this.languages,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark
        ? const Color(0xFF111827)
        : const Color(0xFFE5E7EB);

    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final iconColor = isDark ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedLanguage,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: iconColor),
          style: TextStyle(
            color: textColor,
            fontSize: 14,
          ),
          items: languages.map((lang) {
            return DropdownMenuItem<String>(
              value: lang,
              child: Text('${l10n.changeLanguage} ($lang)'),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            onChanged(value);
          },
        ),
      ),
    );
  }
}
