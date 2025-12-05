import 'package:flutter/material.dart';

Widget buildActionButton({
  required BuildContext context,
  required String label,
  required String activeButton,
  required VoidCallback? onPressed,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  final bool isActive = activeButton == label;

  const goldColor = Color(0xFFFBBF24);
  const darkTextColor = Color(0xFF1E2A36);

  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  if (isDark) {
    if (isActive) {
      bgColor = goldColor;
      borderColor = goldColor;
      textColor = Colors.black;
    } else {
      bgColor = Colors.transparent;
      borderColor = Colors.white30;
      textColor = Colors.white;
    }
  } else {
    if (isActive) {
      bgColor = theme.colorScheme.primary;
      borderColor = theme.colorScheme.primary;
      textColor = Colors.white;
    } else {
      bgColor = Colors.transparent;
      borderColor = const Color(0xFF1E2A36);
      textColor = darkTextColor;
    }
  }

  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: textColor,
      backgroundColor: bgColor,
      side: BorderSide(color: borderColor, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
    ),
  );
}

Widget buildTranslateButton({
  required BuildContext context,
  required List<Map<String, String>> languages,
  required String selectedLanguage,
  required ValueChanged<String> onLanguageSelected,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  const goldColor = Color(0xFFFBBF24);
  const darkTextColor = Color(0xFF1E2A36);

  final Color borderColor =
      isDark ? Colors.white30 : const Color(0xFF1E2A36);
  final Color labelColor = isDark ? Colors.white : darkTextColor;
  final Color iconColor = isDark ? Colors.white : darkTextColor;

  final String labelText = selectedLanguage.isEmpty
      ? 'Language'
      : 'Language: $selectedLanguage';

  return PopupMenuButton<String>(
    onSelected: onLanguageSelected,
    color: isDark
        ? const Color(0xFF111827)
        : Colors.white,
    itemBuilder: (BuildContext context) {
      return languages.map((lang) {
        final isSelected = selectedLanguage == lang['name'];
        final itemColor = isDark
            ? (isSelected ? goldColor : Colors.white)
            : (isSelected ? theme.colorScheme.primary : darkTextColor);

        return PopupMenuItem<String>(
          value: lang['name'],
          child: Row(
            children: [
              Icon(
                Icons.language,
                size: 18,
                color: itemColor,
              ),
              const SizedBox(width: 12),
              Text(
                lang['name']!,
                style: TextStyle(
                  color: itemColor,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (isSelected)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.check,
                    size: 18,
                    color: itemColor,
                  ),
                ),
            ],
          ),
        );
      }).toList();
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            labelText,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.arrow_drop_down,
            size: 20,
            color: iconColor,
          ),
        ],
      ),
    ),
  );
}
