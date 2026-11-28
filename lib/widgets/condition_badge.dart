import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Semantic badge for physical equipment condition (Good, Fair, Damaged, Under Maintenance)
class ConditionBadge extends StatelessWidget {
  final String condition;
  final double fontSize;

  const ConditionBadge({
    super.key,
    required this.condition,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;

    final c = condition.trim().toLowerCase();

    if (c == 'good') {
      bg = AppTheme.statusAvailableBg;
      fg = AppTheme.statusAvailableText;
      icon = Icons.check_circle_outline;
    } else if (c == 'fair') {
      bg = AppTheme.statusPendingBg;
      fg = AppTheme.statusPendingText;
      icon = Icons.info_outline;
    } else if (c == 'damaged') {
      bg = AppTheme.statusOverdueBg;
      fg = AppTheme.statusOverdueText;
      icon = Icons.warning_amber_rounded;
    } else if (c.contains('maintenance')) {
      bg = AppTheme.statusActiveBg;
      fg = AppTheme.statusActiveText;
      icon = Icons.build_circle_outlined;
    } else {
      bg = const Color(0xFFF8F6FC);
      fg = AppTheme.textSecondary;
      icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: fontSize + 1, color: fg),
          const SizedBox(width: 4),
          Text(
            condition,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
