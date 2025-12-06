import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class FilterButtons extends StatelessWidget {
  final String selectedFilter;
  final int totalEmails;
  final int unreadCount;
  final int readCount;
  final ValueChanged<String> onFilterSelected;

  const FilterButtons({
    super.key,
    required this.selectedFilter,
    required this.totalEmails,
    required this.unreadCount,
    required this.readCount,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const lightSelectedBg = Color.fromARGB(255, 34, 139, 244);
    const darkSelectedBg = Color(0xFFFBBF24);

    final selectedBg = isDark ? darkSelectedBg : lightSelectedBg;
    final selectedTextColor = isDark ? Colors.black : Colors.white;

    // **Improved visibility for unselected buttons in light mode**
    final unselectedBg = isDark
        ? Colors.transparent
        : const Color(0xFFE8F1FF);

    final unselectedTextColor =
        isDark ? Colors.white : Colors.black.withOpacity(0.85);

    final borderColorUnselected = isDark
        ? Colors.grey.shade600
        : Colors.blue.withOpacity(0.25);

    final filters = <String, String>{
      '${l10n.filterAll} ($totalEmails)': 'All',
      '${l10n.filterUnread} ($unreadCount)': 'Unread',
      '${l10n.filterRead} ($readCount)': 'Read',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: filters.entries.map((entry) {
          final label = entry.key;
          final value = entry.value;
          final isSelected = selectedFilter == value;

          return GestureDetector(
            onTap: () => onFilterSelected(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? selectedBg : unselectedBg,
                border: Border.all(
                  color: isSelected ? selectedBg : borderColorUnselected,
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? selectedTextColor : unselectedTextColor,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13.5,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
