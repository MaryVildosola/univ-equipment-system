import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/borrowing_model.dart';
import '../../services/borrowing_service.dart';
import '../../utils/date_utils.dart';
import '../../widgets/condition_badge.dart';

class ReturnEquipmentScreen extends StatefulWidget {
  final BorrowingRecordModel record;

  const ReturnEquipmentScreen({
    super.key,
    required this.record,
  });

  @override
  State<ReturnEquipmentScreen> createState() => _ReturnEquipmentScreenState();
}

class _ReturnEquipmentScreenState extends State<ReturnEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final BorrowingService _borrowingService = BorrowingService();
  final _returnNotesController = TextEditingController();

  String _conditionOnReturn = 'Good';
  final List<String> _conditions = ['Good', 'Fair', 'Damaged', 'Under Maintenance'];

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _conditionOnReturn = widget.record.conditionOnRelease;
  }

  @override
  void dispose() {
    _returnNotesController.dispose();
    super.dispose();
  }

  Future<void> _handleReturn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final updated = await _borrowingService.processReturn(
        borrowingId: widget.record.id,
        conditionOnReturn: _conditionOnReturn,
        returnNotes: _returnNotesController.text.trim(),
      );

      if (mounted) {
        setState(() => _isSubmitting = false);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: AppTheme.primary, size: 24),
                SizedBox(width: 8),
                Text('Return Processed'),
              ],
            ),
            content: Text(
              'Equipment "${widget.record.equipment?.name ?? 'item'}" has been successfully returned and checked back into custody.\n\n'
              'Return Condition: ${updated.conditionOnReturn ?? _conditionOnReturn}\n'
              'Item is now restored to AVAILABLE status.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                child: const Text('Complete'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDamaged = _conditionOnReturn == 'Damaged' || _conditionOnReturn == 'Under Maintenance';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Process Equipment Return'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Error banner
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorRedLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppTheme.errorRed, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorMessage!, style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Equipment & Loan Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.record.equipment?.assetCode ?? 'ASSET',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                        ConditionBadge(condition: widget.record.conditionOnRelease),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.record.equipment?.name ?? 'Equipment Item',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow(Icons.person, 'Borrower', widget.record.borrower?.fullName ?? 'N/A'),
                    if (widget.record.issuedAt != null)
                      _buildSummaryRow(Icons.output, 'Issued Date', AppDateUtils.format(widget.record.issuedAt)),
                    if (widget.record.expectedReturnDate != null)
                      _buildSummaryRow(
                        Icons.alarm,
                        'Return Deadline',
                        AppDateUtils.format(widget.record.expectedReturnDate),
                        isOverdue: widget.record.isOverdue,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Physical Inspection & Condition
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Inspection Checklist & Returned Condition', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),

                    // Condition selection chips
                    Wrap(
                      spacing: 8,
                      children: _conditions.map((cond) {
                        final isSel = _conditionOnReturn == cond;
                        Color selColor;
                        if (cond == 'Good') {
                          selColor = AppTheme.statusAvailableIcon;
                        } else if (cond == 'Fair') {
                          selColor = AppTheme.statusPendingIcon;
                        } else {
                          selColor = AppTheme.statusOverdueIcon;
                        }

                        return ChoiceChip(
                          label: Text(cond),
                          selected: isSel,
                          selectedColor: selColor.withValues(alpha: 0.15),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                            color: isSel ? selColor : AppTheme.textSecondary,
                          ),
                          onSelected: (_) {
                            setState(() => _conditionOnReturn = cond);
                          },
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: BorderSide(color: isSel ? selColor : AppTheme.border),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Damaged alert
                    if (isDamaged) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.errorRedLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.warning, size: 18, color: AppTheme.errorRed),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Marking as Damaged will alert property administration for maintenance.',
                                style: TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Return Notes
                    TextFormField(
                      controller: _returnNotesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Inspection Notes / Physical State Remarks',
                        hintText: 'e.g. Returned in full order with cables, lens verified clean.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Process Return Button
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _handleReturn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.assignment_turned_in, size: 18),
                  label: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Process & Complete Return', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value, {bool isOverdue = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(icon, size: 14, color: isOverdue ? AppTheme.errorRed : AppTheme.textSecondary),
          const SizedBox(width: 6),
          Text('$label: ', style: TextStyle(fontSize: 12, color: isOverdue ? AppTheme.errorRed : AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isOverdue ? FontWeight.w800 : FontWeight.w600,
                color: isOverdue ? AppTheme.errorRed : AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
