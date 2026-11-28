import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Reusable search bar with clear button and filter options
class SearchFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final bool hasActiveFilter;

  const SearchFilterBar({
    super.key,
    required this.controller,
    this.hintText = 'Search equipment by name, code, location...',
    this.onChanged,
    this.onClear,
    this.onFilterTap,
    this.hasActiveFilter = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16, right: 10),
            child: Icon(Icons.search, color: AppTheme.primary, size: 20),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                isDense: true,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, size: 18, color: AppTheme.textSecondary),
              onPressed: () {
                controller.clear();
                onClear?.call();
              },
            ),
          if (onFilterTap != null) ...[
            Container(width: 1, height: 24, color: AppTheme.border),
            IconButton(
              icon: Icon(
                Icons.tune,
                size: 20,
                color: hasActiveFilter ? AppTheme.primary : AppTheme.textSecondary,
              ),
              onPressed: onFilterTap,
              tooltip: 'Filter Options',
            ),
          ],
        ],
      ),
    );
  }
}
