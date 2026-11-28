import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/equipment_model.dart';
import 'condition_badge.dart';
import 'glass_card.dart';
import 'status_badge.dart';

/// Equipment catalog item card with specifications, availability, and modern glassmorphic styling
class EquipmentCard extends StatelessWidget {
  final EquipmentModel equipment;
  final VoidCallback onTap;

  const EquipmentCard({
    super.key,
    required this.equipment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 12),
      borderRadius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Asset Code & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.qr_code_2_rounded,
                        size: 14, color: AppTheme.primary),
                    const SizedBox(width: 5),
                    Text(
                      equipment.assetCode,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        letterSpacing: 0.5,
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
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: AppTheme.statusOverdueBorder),
                      ),
                      child: const Text(
                        'Faculty Only',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.statusOverdueText),
                      ),
                    ),
                  ],
                  StatusBadge(status: equipment.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Equipment Name
          Text(
            equipment.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: -0.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Details: Category & Location
          Row(
            children: [
              if (equipment.category != null) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.category_outlined,
                      size: 13, color: AppTheme.primary),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    equipment.category!.name,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.location_on_outlined,
                    size: 13, color: AppTheme.primary),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  equipment.location,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Bottom row: Condition & Details Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ConditionBadge(condition: equipment.condition),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryBorder),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 10,
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
