import 'package:flutter/material.dart';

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
    final filters = {
      "All ($totalEmails)": "All",
      "Unread ($unreadCount)": "Unread",
      "Read ($readCount)": "Read",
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF1E2A36) : Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(15),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}