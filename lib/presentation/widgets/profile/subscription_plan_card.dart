import 'package:flutter/material.dart';

class SubscriptionPlanCard extends StatelessWidget {
  final String planName;
  final String price;
  final List<String> features;
  final bool isSelected;
  final VoidCallback onTap;

  const SubscriptionPlanCard({
    super.key,
    required this.planName,
    required this.price,
    required this.features,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    const goldColor = Color(0xFFFBBF24);
    const darkCardColor = Color(0xFF111827);

    late final Color cardBg;
    late final Color borderColor;
    late final Color titleColor;
    late final Color priceColor;
    late final Color featureColor;
    late final Color bulletColor;

    if (isDark) {
      if (isSelected) {
        cardBg = goldColor;
        borderColor = goldColor;
        titleColor = Colors.black;
        priceColor = Colors.black;
        featureColor = Colors.black87;
        bulletColor = Colors.black87;
      } else {
        cardBg = darkCardColor;
        borderColor = Colors.white.withOpacity(0.1);
        titleColor = Colors.white;
        priceColor = goldColor; // nice accent
        featureColor = Colors.white;
        bulletColor = Colors.white;
      }
    } else {
      final surface = colorScheme.surface;
      final onSurface = colorScheme.onSurface;

      cardBg = isSelected ? colorScheme.primaryContainer : surface;
      borderColor = isSelected ? colorScheme.primary : Colors.transparent;
      titleColor = onSurface;
      priceColor = onSurface;
      featureColor = onSurface.withOpacity(0.8);
      bulletColor = onSurface;
    }
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(isSelected ? 0.4 : 0.25)
                  : Colors.black.withOpacity(0.05),
              blurRadius: isSelected ? 10 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  planName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
                Text(
                  price,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: priceColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        color: bulletColor,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        feature,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: featureColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
