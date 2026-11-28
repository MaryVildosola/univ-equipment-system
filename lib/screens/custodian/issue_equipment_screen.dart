import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/equipment_model.dart';
import '../../models/user_model.dart';
import '../../services/borrowing_service.dart';
import '../../services/equipment_service.dart';
import '../../utils/date_utils.dart';

class IssueEquipmentScreen extends StatefulWidget {
  final EquipmentModel? preselectedEquipment;
  final UserModel? preselectedBorrower;
  final int? reservationId;
  final DateTime? preselectedReturnDate;

  const IssueEquipmentScreen({
    super.key,
    this.preselectedEquipment,
    this.preselectedBorrower,
    this.reservationId,
    this.preselectedReturnDate,
  });

  @override
  State<IssueEquipmentScreen> createState() => _IssueEquipmentScreenState();
}

class _IssueEquipmentScreenState extends State<IssueEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final BorrowingService _borrowingService = BorrowingService();
  final EquipmentService _equipmentService = EquipmentService();

  EquipmentModel? _equipment;
  final _borrowerIdController = TextEditingController();
  final _releaseNotesController = TextEditingController();

  late DateTime _returnDate;
  late TimeOfDay _returnTime;
  String _conditionOnRelease = 'Good';

  final List<String> _conditions = [
    'Good',
    'Fair',
    'Damaged',
    'Under Maintenance'
  ];

  bool _isSubmitting = false;
  String? _errorMessage;

  List<EquipmentModel> _availableEquipment = [];
  bool _isLoadingEquipment = false;

  @override
  void initState() {
    super.initState();
    _equipment = widget.preselectedEquipment;

    if (widget.preselectedBorrower != null) {
      _borrowerIdController.text = widget.preselectedBorrower!.id.toString();
    }

    final targetDate = widget.preselectedReturnDate != null
        ? AppDateUtils.toLocal(widget.preselectedReturnDate)
        : DateTime.now().add(const Duration(days: 1));
    _returnDate = targetDate;
    _returnTime = TimeOfDay(hour: targetDate.hour, minute: 0);

    if (_equipment == null) {
      _loadAvailableEquipment();
    }
  }

  @override
  void dispose() {
    _borrowerIdController.dispose();
    _releaseNotesController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailableEquipment() async {
    setState(() => _isLoadingEquipment = true);
    try {
      final items = await _equipmentService.getEquipment(
          status: 'Available', isActive: true);
      if (mounted) {
        setState(() {
          _availableEquipment = items;
          _isLoadingEquipment = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingEquipment = false);
    }
  }

  DateTime _combineDateTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickReturnDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _returnDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );

    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: _returnTime,
      );

      if (pickedTime != null && mounted) {
        setState(() {
          _returnDate = pickedDate;
          _returnTime = pickedTime;
        });
      }
    }
  }

  Future<void> _handleIssue() async {
    if (!_formKey.currentState!.validate()) return;

    if (_equipment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select an equipment item to issue.')),
      );
      return;
    }

    final borrowerId = int.tryParse(_borrowerIdController.text.trim());
    if (borrowerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter a valid numeric Borrower User ID.')),
      );
      return;
    }

    final returnDateTime = _combineDateTime(_returnDate, _returnTime);
    if (returnDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Expected return date must be in the future.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final record = await _borrowingService.issueEquipment(
        equipmentId: _equipment!.id,
        borrowerId: borrowerId,
        expectedReturnDate: returnDateTime,
        conditionOnRelease: _conditionOnRelease,
        releaseNotes: _releaseNotesController.text.trim(),
        reservationId: widget.reservationId,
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
                Text('Equipment Issued'),
              ],
            ),
            content: Text(
              'Issuance Record #${record.id} created successfully.\n'
              'Item: ${_equipment!.name}\n'
              'Status: ACTIVE LOAN',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context, true);
                },
                style:
                    ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                child: const Text('Done'),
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
    final returnCombined = _combineDateTime(_returnDate, _returnTime);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Issue Equipment to Borrower'),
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
                    border: Border.all(
                        color: AppTheme.errorRed.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.errorRed, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(
                                color: Color(0xFF991B1B), fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Equipment Selection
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
                    const Text('Selected Asset',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    if (_equipment != null) ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _equipment!.assetCode,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _equipment!.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Location: ${_equipment!.location}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                    ] else ...[
                      _isLoadingEquipment
                          ? const Center(child: CircularProgressIndicator())
                          : DropdownButtonFormField<EquipmentModel>(
                              decoration: const InputDecoration(
                                  labelText: 'Choose Available Equipment'),
                              items: _availableEquipment.map((eq) {
                                return DropdownMenuItem(
                                  value: eq,
                                  child: Text('${eq.assetCode} - ${eq.name}',
                                      overflow: TextOverflow.ellipsis),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _equipment = val;
                                });
                              },
                            ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Borrower Details Card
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
                    const Text('Borrower Assignment',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    if (widget.preselectedBorrower != null) ...[
                      Row(
                        children: [
                          const Icon(Icons.person,
                              color: AppTheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.preselectedBorrower!.fullName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                Text(
                                  'User ID: ${widget.preselectedBorrower!.id} • ${widget.preselectedBorrower!.department}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _borrowerIdController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Borrower User ID (e.g. 5)',
                          hintText: 'Enter borrower user database ID',
                          prefixIcon: Icon(Icons.person_outline, size: 20),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter borrower ID'
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Condition & Schedule Card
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
                    const Text('Handover Verification',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),

                    // Condition dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _conditionOnRelease,
                      decoration: const InputDecoration(
                          labelText: 'Physical Condition on Release'),
                      items: _conditions
                          .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _conditionOnRelease = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),

                    // Return Date Picker
                    InkWell(
                      onTap: _pickReturnDateTime,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.event_busy,
                                color: AppTheme.primary, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Expected Return Deadline',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary)),
                                  const SizedBox(height: 2),
                                  Text(AppDateUtils.format(returnCombined),
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                            const Icon(Icons.edit_calendar,
                                size: 18, color: AppTheme.textSecondary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Release notes
                    TextFormField(
                      controller: _releaseNotesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Release Notes / Accessories Included',
                        hintText:
                            'e.g. Handed over with power brick, lens cap, and HDMI cable.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _handleIssue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.outbox, size: 18),
                  label: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Confirm Physical Issuance',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
