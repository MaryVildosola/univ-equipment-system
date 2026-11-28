import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/reservation_model.dart';
import '../../services/reservation_service.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_badge.dart';
import 'issue_equipment_screen.dart';

class PendingRequestsScreen extends StatefulWidget {
  final VoidCallback onOpenScanner;

  const PendingRequestsScreen({
    super.key,
    required this.onOpenScanner,
  });

  @override
  State<PendingRequestsScreen> createState() => _PendingRequestsScreenState();
}

class _PendingRequestsScreenState extends State<PendingRequestsScreen> {
  final ReservationService _reservationService = ReservationService();
  List<ReservationModel> _requests = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items =
          await _reservationService.getReservations(status: 'Pending');
      if (mounted) {
        setState(() {
          _requests = items;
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

  void _showReviewDialog(ReservationModel res, String action) {
    final notesController = TextEditingController();
    final isApprove = action == 'approve';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              isApprove ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: isApprove ? AppTheme.primary : AppTheme.statusOverdueIcon,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              isApprove ? 'Approve Reservation' : 'Reject Reservation',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Equipment: ${res.equipment?.name ?? res.equipment?.assetCode ?? 'Item'}\n'
                'Borrower: ${res.borrower?.fullName ?? 'User'}',
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: isApprove
                      ? 'Approval Notes (Required)'
                      : 'Rejection Reason (Required)',
                  hintText: isApprove
                      ? 'e.g. Approved. Please pick up at Lab 301 before 10 AM.'
                      : 'e.g. Equipment scheduled for maintenance or conflicting class schedule.',
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 3) {
                    return 'Please enter at least 3 characters of review notes.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);

              try {
                final updated = await _reservationService.reviewReservation(
                  reservationId: res.id,
                  action: action,
                  reviewNotes: notesController.text.trim(),
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isApprove
                            ? 'Reservation #${updated.id} approved successfully!'
                            : 'Reservation #${updated.id} rejected.',
                      ),
                      backgroundColor: isApprove
                          ? AppTheme.primary
                          : AppTheme.statusOverdueIcon,
                    ),
                  );

                  // If approved, offer shortcut to immediately issue
                  if (isApprove) {
                    _offerImmediateIssuance(updated);
                  }
                  _loadRequests();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: AppTheme.statusOverdueIcon),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isApprove ? AppTheme.primary : AppTheme.statusOverdueIcon,
            ),
            child: Text(isApprove ? 'Confirm Approval' : 'Confirm Rejection'),
          ),
        ],
      ),
    );
  }

  void _offerImmediateIssuance(ReservationModel res) {
    if (res.equipment == null || res.borrower == null) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.output, color: AppTheme.primary, size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Proceed to Issue Equipment?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'The reservation for "${res.equipment!.name}" is now approved. If the borrower is at the custody desk, you can issue the physical unit immediately.',
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => IssueEquipmentScreen(
                        preselectedEquipment: res.equipment,
                        preselectedBorrower: res.borrower,
                        reservationId: res.id,
                        preselectedReturnDate: res.requestedEndDate,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.outbox, size: 18),
                label: const Text('Issue Physical Unit Now'),
                style:
                    ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Later (Keep Approved)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Pending Queue (${_requests.length})'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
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
            onPressed: _loadRequests,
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
                  onAction: _loadRequests,
                )
              : _requests.isEmpty
                  ? EmptyState(
                      icon: Icons.done_all,
                      imagePath: 'assets/images/clipboard_check.jpg',
                      title: 'Queue is Clear',
                      message:
                          'No pending reservation requests awaiting review.',
                      actionLabel: 'Refresh Queue',
                      onAction: _loadRequests,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadRequests,
                      color: AppTheme.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                        itemCount: _requests.length,
                        itemBuilder: (context, index) {
                          final res = _requests[index];

                          return GlassCard(
                            margin: const EdgeInsets.only(bottom: 14),
                            borderRadius: 22,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top row: Asset Code & Status
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryTint,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: AppTheme.primaryBorder),
                                      ),
                                      child: Text(
                                        res.equipment?.assetCode ?? 'ASSET',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primary),
                                      ),
                                    ),
                                    StatusBadge(status: res.status),
                                  ],
                                ),
                                const SizedBox(height: 10),

                                // Equipment Title
                                Text(
                                  res.equipment?.name ?? 'Equipment Item',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary),
                                ),
                                const SizedBox(height: 8),

                                // Borrower Card
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppTheme.border),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.person,
                                          size: 20, color: AppTheme.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              res.borrower?.fullName ??
                                                  'Borrower',
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.textPrimary),
                                            ),
                                            Text(
                                              '${res.borrower?.department ?? ''} • ID: ${res.borrower?.studentOrEmployeeId ?? 'N/A'}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppTheme.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Schedule
                                _buildDetailRow(
                                    Icons.calendar_today_outlined,
                                    'Requested Pickup',
                                    AppDateUtils.format(
                                        res.requestedStartDate)),
                                _buildDetailRow(
                                    Icons.event_available_outlined,
                                    'Scheduled Return',
                                    AppDateUtils.format(res.requestedEndDate)),

                                // Purpose
                                if (res.purpose.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Purpose: ${res.purpose}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textPrimary,
                                        fontStyle: FontStyle.italic),
                                  ),
                                ],
                                const Divider(height: 20),

                                // Action Buttons (Approve / Reject)
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _showReviewDialog(res, 'reject'),
                                        icon: const Icon(Icons.close,
                                            size: 16, color: AppTheme.errorRed),
                                        label: const Text('Reject',
                                            style: TextStyle(
                                                color: AppTheme.errorRed)),
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                              color: Color(0xFFFCA5A5)),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            _showReviewDialog(res, 'approve'),
                                        icon: const Icon(Icons.check, size: 16),
                                        label: const Text('Approve'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primary,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
