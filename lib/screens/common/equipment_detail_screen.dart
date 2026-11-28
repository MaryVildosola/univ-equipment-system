import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/equipment_model.dart';
import '../../services/equipment_service.dart';
import '../../state/auth_provider.dart';
import '../../widgets/status_badge.dart';
import '../borrower/reservation_form_screen.dart';
import '../custodian/issue_equipment_screen.dart';

class EquipmentDetailScreen extends StatefulWidget {
  final int equipmentId;
  final EquipmentModel? initialEquipment;
  final AuthProvider? authProvider;

  const EquipmentDetailScreen({
    super.key,
    required this.equipmentId,
    this.initialEquipment,
    this.authProvider,
  });

  @override
  State<EquipmentDetailScreen> createState() => _EquipmentDetailScreenState();
}

class _EquipmentDetailScreenState extends State<EquipmentDetailScreen> {
  final EquipmentService _equipmentService = EquipmentService();
  EquipmentModel? _equipment;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _equipment = widget.initialEquipment;
    if (_equipment == null) {
      _fetchEquipment();
    }
  }

  Future<void> _fetchEquipment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final item =
          await _equipmentService.getEquipmentDetail(widget.equipmentId);
      if (mounted) {
        setState(() {
          _equipment = item;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _toggleActive() async {
    if (_equipment == null) return;
    try {
      final res = await _equipmentService.toggleActive(_equipment!.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['detail'] ?? 'Status updated')),
        );
        _fetchEquipment();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  IconData _getCategoryIcon(EquipmentModel eq) {
    final cat = (eq.category?.name ?? eq.itemType).toLowerCase();
    if (cat.contains('camera') ||
        cat.contains('audio') ||
        cat.contains('visual') ||
        cat.contains('media')) {
      return Icons.camera_alt_rounded;
    }
    if (cat.contains('lab') ||
        cat.contains('robot') ||
        cat.contains('electronic')) {
      return Icons.precision_manufacturing_rounded;
    }
    if (cat.contains('sport') || cat.contains('athletic')) {
      return Icons.sports_basketball_rounded;
    }
    if (cat.contains('book') || cat.contains('reference')) {
      return Icons.menu_book_rounded;
    }
    return Icons.inventory_2_rounded;
  }

  void _showQrModal(BuildContext context) {
    if (_equipment == null) return;
    final eq = _equipment!;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              eq.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Asset Code: ${eq.assetCode}',
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: eq.fullQrCodeUrl.isNotEmpty
                  ? Image.network(
                      eq.fullQrCodeUrl,
                      width: 180,
                      height: 180,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.qr_code_2,
                        size: 160,
                        color: AppTheme.primary,
                      ),
                    )
                  : const Icon(
                      Icons.qr_code_2,
                      size: 160,
                      color: AppTheme.primary,
                    ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Show this QR code at the custody desk for quick verification.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _equipment == null) {
      return const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    if (_errorMessage != null && _equipment == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppTheme.errorRed),
                const SizedBox(height: 12),
                Text(_errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _fetchEquipment,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final eq = _equipment!;
    final screenHeight = MediaQuery.of(context).size.height;
    final heroHeight = (screenHeight * 0.35).clamp(240.0, 320.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Scrollable Body
          SingleChildScrollView(
            child: Column(
              children: [
                // 1. Top Hero Banner (~35% screen height)
                _buildHeroBanner(eq, heroHeight),

                // 2. Overlapping White Rounded Sheet (borderRadius: 30)
                _buildOverlappingSheet(eq),
              ],
            ),
          ),

          // Floating Navigation Buttons (Back & QR)
          _buildFloatingTopButtons(),
        ],
      ),
      bottomNavigationBar: _buildStickyBottomCTA(eq),
    );
  }

  Widget _buildFloatingTopButtons() {
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: topPadding + 8,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Circular White Back Button
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppTheme.primary,
                size: 18,
              ),
            ),
          ),

          // Circular White QR / Share Button
          InkWell(
            onTap: () => _showQrModal(context),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.qr_code_2_rounded,
                color: AppTheme.primary,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(EquipmentModel eq, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ambient circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),

          // Center Large Equipment Visual
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  _getCategoryIcon(eq),
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  eq.itemType.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverlappingSheet(EquipmentModel eq) {
    return Transform.translate(
      offset: const Offset(0, -28),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Name, Subtitle, Badges
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eq.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${eq.category?.name ?? 'Equipment'} • ${eq.assetCode}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusBadge(status: eq.status),
                          if (eq.isFacultyOnly)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.statusOverdueBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppTheme.statusOverdueBorder),
                              ),
                              child: const Text(
                                'FACULTY ONLY',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.statusOverdueText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          if (!eq.isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.errorRedLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'DEACTIVATED',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.errorRed,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTint,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryBorder),
                  ),
                  child: const Icon(
                    Icons.bookmark_outline_rounded,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // 4-Column Minimal Spec Icon Row
            _buildSpecIconRow(eq),
            const SizedBox(height: 24),

            // "Equipment Overview" Section
            const Text(
              'Equipment Overview',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              eq.description.isNotEmpty
                  ? eq.description
                  : 'Standard university academic equipment maintained under campus custody protocol. Clean, calibrated, and ready for scheduled laboratory or classroom borrowing.',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // Additional details in soft card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                      Icons.place_outlined, 'Location', eq.location),
                  _buildDetailRow(Icons.security_outlined, 'Access Rule',
                      eq.accessLevelDisplay),
                  if (eq.serialNumber != null && eq.serialNumber!.isNotEmpty)
                    _buildDetailRow(Icons.numbers_outlined, 'Serial Number',
                        eq.serialNumber!),
                  _buildDetailRow(
                      Icons.history_outlined,
                      'Maintenance Status',
                      eq.condition),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecIconRow(EquipmentModel eq) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.primaryTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryBorder, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSpecCol(
            icon: Icons.verified_outlined,
            value: eq.condition,
            label: 'Condition',
          ),
          _buildSpecCol(
            icon: Icons.place_outlined,
            value: eq.location,
            label: 'Location',
          ),
          _buildSpecCol(
            icon: Icons.security_outlined,
            value: eq.isFacultyOnly ? 'Faculty' : 'All Roles',
            label: 'Access',
          ),
          _buildSpecCol(
            icon: Icons.schedule_rounded,
            value: eq.status,
            label: 'Status',
          ),
        ],
      ),
    );
  }

  Widget _buildSpecCol({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppTheme.primary, size: 18),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 65,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyBottomCTA(EquipmentModel eq) {
    final isStudent = widget.authProvider?.currentUser?.isStudent == true;
    final isRestricted = eq.isFacultyOnly && isStudent;
    final isCustodian = widget.authProvider?.isCustodianOrAdmin == true;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppTheme.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // If restricted for student
            if (isRestricted) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.statusOverdueBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.statusOverdueBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 16, color: AppTheme.statusOverdueIcon),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Restricted to Faculty only. Students cannot reserve this item.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.statusOverdueText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Main Sticky Pill CTA Button
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: (!isRestricted && eq.canBeReserved)
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ReservationFormScreen(equipment: eq),
                              ),
                            ).then((_) => _fetchEquipment());
                          }
                        : null,
                    borderRadius: BorderRadius.circular(32),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        gradient: (!isRestricted && eq.canBeReserved)
                            ? AppTheme.primaryGradient
                            : null,
                        color: (!isRestricted && eq.canBeReserved)
                            ? null
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: (!isRestricted && eq.canBeReserved)
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRestricted
                                    ? 'Faculty Restricted'
                                    : eq.canBeReserved
                                        ? 'Reserve Equipment'
                                        : 'Currently Unavailable',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: (!isRestricted && eq.canBeReserved)
                                      ? Colors.white
                                      : const Color(0xFF64748B),
                                ),
                              ),
                              Text(
                                isRestricted
                                    ? 'Requires faculty privileges'
                                    : eq.canBeReserved
                                        ? 'Tap to select schedule'
                                        : 'Checked out or undergoing maintenance',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: (!isRestricted && eq.canBeReserved)
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: (!isRestricted && eq.canBeReserved)
                                  ? Colors.white
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: (!isRestricted && eq.canBeReserved)
                                  ? AppTheme.primary
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Custodian Direct Issuance & Deactivate Actions
                if (isCustodian) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              IssueEquipmentScreen(preselectedEquipment: eq),
                        ),
                      ).then((_) => _fetchEquipment());
                    },
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTint,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primaryBorder),
                      ),
                      child: const Icon(Icons.outbox_rounded,
                          color: AppTheme.primary, size: 22),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: _toggleActive,
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: eq.isActive
                            ? AppTheme.statusOverdueBg
                            : AppTheme.statusAvailableBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: eq.isActive
                                ? AppTheme.statusOverdueBorder
                                : AppTheme.statusAvailableBorder),
                      ),
                      child: Icon(
                        eq.isActive
                            ? Icons.archive_outlined
                            : Icons.unarchive_outlined,
                        color: eq.isActive
                            ? AppTheme.statusOverdueIcon
                            : AppTheme.statusAvailableIcon,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
