import 'package:flutter/material.dart';

Widget buildActionButton({
  required BuildContext context,
  required String label,
  required String activeButton,
  required VoidCallback? onPressed,
}) {
  final bool isActive = activeButton == label;

  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: isActive ? Colors.white : const Color(0xFF1E2A36),
      backgroundColor: isActive ? const Color(0xFF1E2A36) : Colors.transparent,
      side: const BorderSide(color: Color(0xFF1E2A36), width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isActive ? Colors.white : const Color(0xFF1E2A36),
      ),
    ),
  );
}

/// Build the translate popup button with language options.
Widget buildTranslateButton({
  required List<Map<String, String>> languages,
  required String selectedLanguage,
  required ValueChanged<String> onLanguageSelected,
}) {
  return PopupMenuButton<String>(
    onSelected: onLanguageSelected,
    itemBuilder: (BuildContext context) {
      return languages.map((lang) {
        return PopupMenuItem<String>(
          value: lang['name'],
          child: Row(
            children: [
              Icon(
                Icons.language,
                size: 18,
                color: selectedLanguage == lang['name']
                    ? const Color(0xFF4BC6FB)
                    : Colors.grey,
              ),
              const SizedBox(width: 12),
              Text(
                lang['name']!,
                style: TextStyle(
                  color: selectedLanguage == lang['name']
                      ? const Color(0xFF4BC6FB)
                      : Colors.black87,
                  fontWeight: selectedLanguage == lang['name']
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              if (selectedLanguage == lang['name'])
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.check,
                    size: 18,
                    color: Color(0xFF4BC6FB),
                  ),
                ),
            ],
          ),
        );
      }).toList();
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF1E2A36), width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Translate",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E2A36),
            ),
          ),
          SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, size: 20, color: Color(0xFF1E2A36)),
        ],
      ),
    ),
  );
}
