import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/equipment_model.dart';
import 'condition_badge.dart';
import 'status_badge.dart';

/// Bento-styled Equipment Card supporting wide hero and 2-column grid formats
class EquipmentBentoCard extends StatelessWidget {
  final EquipmentModel equipment;
  final VoidCallback onTap;
  final bool isWide;

  const EquipmentBentoCard({
    super.key,
    required this.equipment,
    required this.onTap,
    this.isWide = false,
  });

  IconData _getCategoryIcon() {
    final cat = (equipment.category?.name ?? equipment.itemType).toLowerCase();
    if (cat.contains('camera') || cat.contains('audio') || cat.contains('visual') || cat.contains('media')) {
      return Icons.camera_alt_outlined;
    }
    if (cat.contains('lab') || cat.contains('robot') || cat.contains('electronic')) {
      return Icons.precision_manufacturing_outlined;
    }
    if (cat.contains('sport') || cat.contains('athletic')) {
      return Icons.sports_basketball_outlined;
    }
    if (cat.contains('book') || cat.contains('reference')) {
      return Icons.menu_book_rounded;
    }
    return Icons.inventory_2_outlined;
  }

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return _buildWideCard();
    }
    return _buildGridCard();
  }

  Widget _buildWideCard() {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEFEAF9), Color(0xFFF8ECF4), Color(0xFFFDF0E6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.primaryBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Large translucent category icon watermark on right
            Positioned(
              right: -8,
              top: -8,
              child: Icon(
                _getCategoryIcon(),
                size: 110,
                color: AppTheme.primary.withValues(alpha: 0.08),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Code Pill + Status & Faculty-Only Badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.primaryBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.qr_code_2_rounded,
                              size: 13, color: AppTheme.primary),
                          const SizedBox(width: 5),
                          Text(
                            equipment.assetCode,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        if (equipment.isFacultyOnly) ...[
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.statusOverdueBg,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: AppTheme.statusOverdueBorder),
                            ),
                            child: const Text(
                              'Faculty Only',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.statusOverdueText,
                              ),
                            ),
                          ),
                        ],
                        StatusBadge(status: equipment.status),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Middle Section: Icon Container + Name & Category/Location
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primaryBorder,
                            width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(_getCategoryIcon(),
                          color: AppTheme.primary, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            equipment.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (equipment.category != null) ...[
                                Flexible(
                                  child: Text(
                                    equipment.category!.name,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppTheme.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Text(' • ',
                                    style:
                                        TextStyle(color: AppTheme.textMuted)),
                              ],
                              Flexible(
                                child: Text(
                                  equipment.location,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Bottom Row: Condition + White Circular Arrow Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ConditionBadge(condition: equipment.condition),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 17),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard() {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEFEAF9), Color(0xFFF5EEF9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primaryBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: Status Pill + Faculty-Only lock
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: StatusBadge(
                    status: equipment.status,
                    fontSize: 11.5,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                  ),
                ),
                if (equipment.isFacultyOnly)
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppTheme.statusOverdueBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.statusOverdueBorder),
                    ),
                    child: const Icon(Icons.lock_rounded,
                        size: 12, color: AppTheme.statusOverdueText),
                  ),
              ],
            ),

            // Center: Clean Category Icon (flexible so it never overflows)
            Expanded(
              child: Center(
                child: Icon(
                  _getCategoryIcon(),
                  size: 46,
                  color: AppTheme.primary.withValues(alpha: 0.55),
                ),
              ),
            ),

            // Bottom: Equipment Name (16sp bold, max 2 lines) + Arrow Button
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    equipment.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
