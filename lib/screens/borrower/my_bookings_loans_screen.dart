import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/borrowing_model.dart';
import '../../models/reservation_model.dart';
import '../../services/borrowing_service.dart';
import '../../services/reservation_service.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_badge.dart';
import '../common/equipment_detail_screen.dart';

class MyBookingsLoansScreen extends StatefulWidget {
  final VoidCallback onOpenScanner;

  const MyBookingsLoansScreen({
    super.key,
    required this.onOpenScanner,
  });

  @override
  State<MyBookingsLoansScreen> createState() => _MyBookingsLoansScreenState();
}

class _MyBookingsLoansScreenState extends State<MyBookingsLoansScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ReservationService _reservationService = ReservationService();
  final BorrowingService _borrowingService = BorrowingService();

  List<ReservationModel> _reservations = [];
  List<BorrowingRecordModel> _borrowings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _reservationService.getReservations(),
        _borrowingService.getBorrowings(),
      ]);

      if (mounted) {
        setState(() {
          _reservations = results[0] as List<ReservationModel>;
          _borrowings = results[1] as List<BorrowingRecordModel>;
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

  Future<void> _cancelReservation(ReservationModel res) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Reservation?'),
        content: Text(
            'Are you sure you want to cancel the reservation for "${res.equipment?.name ?? 'item'}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('No, Keep')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Cancel Request'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _reservationService.cancelReservation(res.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reservation request cancelled.')),
          );
          _loadData();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not cancel: $e')),
          );
        }
      }
    }
  }

  void _showBorrowingDetailSheet(BorrowingRecordModel item) {
    final isOverdue = item.isOverdue;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Status & Asset Code
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(status: item.status),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primaryBorder),
                  ),
                  child: Text(
                    item.equipment?.assetCode ?? 'ASSET',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Equipment Name
            Text(
              item.equipment?.name ?? 'Equipment Item',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Overdue Banner if applicable
            if (isOverdue) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.statusOverdueBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.statusOverdueBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        size: 20, color: AppTheme.statusOverdueIcon),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'OVERDUE: ${item.timeRemainingOrOverdue ?? 'Return deadline has passed.'}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.statusOverdueText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Detail Rows
            if (item.issuedAt != null)
              _buildSheetRow(Icons.output_rounded, 'Issued At',
                  AppDateUtils.format(item.issuedAt)),
            if (item.expectedReturnDate != null)
              _buildSheetRow(
                Icons.event_busy_rounded,
                'Return Deadline',
                AppDateUtils.format(item.expectedReturnDate),
                isAlert: isOverdue,
              ),
            if (item.returnedAt != null)
              _buildSheetRow(Icons.check_circle_outline_rounded, 'Returned On',
                  AppDateUtils.format(item.returnedAt)),
            _buildSheetRow(Icons.verified_outlined, 'Release Condition',
                item.conditionOnRelease),
            if (item.conditionOnReturn != null)
              _buildSheetRow(Icons.assessment_outlined, 'Return Condition',
                  item.conditionOnReturn!),
            if (item.issuedBy != null)
              _buildSheetRow(
                Icons.person_outline_rounded,
                'Custodian',
                '${item.issuedBy!.fullName}${item.issuedBy!.studentOrEmployeeId != null && item.issuedBy!.studentOrEmployeeId!.isNotEmpty ? ' (${item.issuedBy!.studentOrEmployeeId})' : ''}',
              ),
            if (item.returnNotes != null && item.returnNotes!.isNotEmpty)
              _buildSheetRow(
                  Icons.notes_rounded, 'Custodian Notes', item.returnNotes!),

            if (item.equipment != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EquipmentDetailScreen(
                          equipmentId: item.equipment!.id,
                          initialEquipment: item.equipment,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline_rounded, size: 18),
                  label: const Text('View Equipment Specs',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showReservationDetailSheet(ReservationModel res) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Status & Asset Code
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(status: res.status),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primaryBorder),
                  ),
                  child: Text(
                    res.equipment?.assetCode ?? 'ASSET',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Equipment Name
            Text(
              res.equipment?.name ?? 'Equipment Item',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Dates
            _buildSheetRow(Icons.calendar_today_outlined, 'Requested Pickup',
                AppDateUtils.format(res.requestedStartDate)),
            _buildSheetRow(Icons.event_available_outlined, 'Scheduled Return',
                AppDateUtils.format(res.requestedEndDate)),

            // Academic Purpose
            if (res.purpose.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Purpose',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      res.purpose,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Review / Rejection Notes
            if (res.reviewNotes != null && res.reviewNotes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: res.isApproved
                      ? AppTheme.statusActiveBg
                      : AppTheme.statusOverdueBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: res.isApproved
                        ? AppTheme.statusActiveBorder
                        : AppTheme.statusOverdueBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      res.isApproved
                          ? 'Custodian Approval Notes'
                          : 'Custodian Rejection Reason',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: res.isApproved
                            ? AppTheme.statusActiveText
                            : AppTheme.statusOverdueText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      res.reviewNotes!,
                      style: TextStyle(
                        fontSize: 14,
                        color: res.isApproved
                            ? AppTheme.statusActiveText
                            : AppTheme.statusOverdueText,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Actions
            const SizedBox(height: 20),
            Row(
              children: [
                if (res.isPending) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _cancelReservation(res);
                      },
                      icon: const Icon(Icons.cancel_outlined,
                          size: 18, color: AppTheme.errorRed),
                      label: const Text('Cancel',
                          style: TextStyle(
                              color: AppTheme.errorRed,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFFCA5A5)),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (res.equipment != null)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EquipmentDetailScreen(
                              equipmentId: res.equipment!.id,
                              initialEquipment: res.equipment,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.info_outline_rounded, size: 18),
                      label: const Text('View Specs',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheetRow(IconData icon, String label, String value,
      {bool isAlert = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              size: 18,
              color: isAlert ? AppTheme.statusOverdueIcon : AppTheme.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isAlert
                    ? AppTheme.statusOverdueText
                    : AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isAlert ? FontWeight.w700 : FontWeight.w600,
                color:
                    isAlert ? AppTheme.statusOverdueText : AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeBorrowings =
        _borrowings.where((b) => b.isActive || b.isOverdue).toList();
    final pastBorrowings = _borrowings.where((b) => b.isReturned).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Bookings & Loans'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25), width: 1),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppTheme.primary,
              unselectedLabelColor: Colors.white.withValues(alpha: 0.85),
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 12.5),
              tabs: [
                Tab(text: 'Active (${activeBorrowings.length})'),
                Tab(text: 'Pending (${_reservations.length})'),
                Tab(text: 'History (${pastBorrowings.length})'),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan Asset QR',
            onPressed: widget.onOpenScanner,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary))
          : _errorMessage != null
              ? EmptyState(
                  icon: Icons.cloud_off,
                  title: 'Connection Issue',
                  message: _errorMessage!,
                  actionLabel: 'Try Again',
                  onAction: _loadData,
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildActiveLoansTab(activeBorrowings),
                    _buildReservationsTab(_reservations),
                    _buildHistoryTab(pastBorrowings),
                  ],
                ),
    );
  }

  Widget _buildActiveLoansTab(List<BorrowingRecordModel> list) {
    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.check_circle_outline,
        imagePath: 'assets/images/clipboard_check.jpg',
        title: 'No Active Loans',
        message:
            'You have no equipment currently checked out. Browse the catalog or scan an asset QR code to make a reservation.',
        actionLabel: 'Scan Asset QR',
        onAction: widget.onOpenScanner,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          final isOverdue = item.isOverdue;
          final dueStr = item.expectedReturnDate != null
              ? 'Due: ${AppDateUtils.formatCompact(item.expectedReturnDate)}'
              : 'Active Loan';

          return GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            borderRadius: 20,
            padding: const EdgeInsets.all(16),
            onTap: () => _showBorrowingDetailSheet(item),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StatusBadge(status: item.status),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppTheme.textMuted, size: 22),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.equipment?.name ?? 'Equipment Item',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      isOverdue
                          ? Icons.warning_amber_rounded
                          : Icons.schedule_rounded,
                      size: 16,
                      color: isOverdue
                          ? AppTheme.statusOverdueIcon
                          : AppTheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dueStr,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isOverdue
                            ? AppTheme.statusOverdueText
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReservationsTab(List<ReservationModel> list) {
    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_today_outlined,
        imagePath: 'assets/images/doc_chart.jpg',
        title: 'No Reservations',
        message:
            'You have not submitted any equipment reservation requests yet.',
        actionLabel: 'Browse Catalog',
        onAction: () => Navigator.pop(context),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final res = list[index];
          final pickupStr =
              AppDateUtils.formatCompact(res.requestedStartDate);
          final returnStr = AppDateUtils.formatCompact(res.requestedEndDate);
          final isRejected = res.status.toUpperCase() == 'REJECTED';

          return GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            borderRadius: 20,
            padding: const EdgeInsets.all(16),
            onTap: () => _showReservationDetailSheet(res),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StatusBadge(status: res.status),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppTheme.textMuted, size: 22),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  res.equipment?.name ?? 'Equipment Item',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.date_range_rounded,
                        size: 16, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Pickup: $pickupStr • Return: $returnStr',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (isRejected &&
                    res.reviewNotes != null &&
                    res.reviewNotes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.statusOverdueBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.statusOverdueBorder),
                    ),
                    child: const Text(
                      'Tap to view rejection reason →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.statusOverdueText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryTab(List<BorrowingRecordModel> list) {
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.history,
        imagePath: 'assets/images/history_clock.jpg',
        title: 'No Past History',
        message:
            'Completed and returned equipment borrowings will appear here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          final returnedStr = item.returnedAt != null
              ? 'Returned: ${AppDateUtils.formatCompact(item.returnedAt)}'
              : 'Returned';

          return GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            borderRadius: 20,
            padding: const EdgeInsets.all(16),
            onTap: () => _showBorrowingDetailSheet(item),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StatusBadge(status: 'RETURNED'),
                    Icon(Icons.chevron_right_rounded,
                        color: AppTheme.textMuted, size: 22),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.equipment?.name ?? 'Equipment Item',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded,
                        size: 16, color: AppTheme.statusAvailableIcon),
                    const SizedBox(width: 6),
                    Text(
                      returnedStr,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
