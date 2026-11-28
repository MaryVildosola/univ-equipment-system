import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Semantic status badge with HCI-focused color palette
class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  final EdgeInsets padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;

    final s = status.trim().toLowerCase();

    switch (s) {
      case 'available':
        bg = AppTheme.statusAvailableBg;
        fg = AppTheme.statusAvailableText;
        border = AppTheme.statusAvailableBorder;
        break;

      case 'approved':
      case 'active':
        bg = AppTheme.statusActiveBg;
        fg = AppTheme.statusActiveText;
        border = AppTheme.statusActiveBorder;
        break;

      case 'pending':
      case 'reserved':
        bg = AppTheme.statusPendingBg;
        fg = AppTheme.statusPendingText;
        border = AppTheme.statusPendingBorder;
        break;

      case 'overdue':
      case 'rejected':
        bg = AppTheme.statusOverdueBg;
        fg = AppTheme.statusOverdueText;
        border = AppTheme.statusOverdueBorder;
        break;

      case 'returned':
        bg = const Color(0xFFF5F3FF);
        fg = const Color(0xFF475569);
        border = const Color(0xFFDDD6FE);
        break;

      case 'deactivated':
      case 'cancelled':
        bg = const Color(0xFFF8F6FC);
        fg = AppTheme.textMuted;
        border = AppTheme.border;
        break;

      default:
        bg = const Color(0xFFF8F6FC);
        fg = AppTheme.textPrimary;
        border = AppTheme.border;
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
