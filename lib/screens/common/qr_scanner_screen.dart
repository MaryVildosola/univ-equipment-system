import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../config/app_theme.dart';
import '../../models/equipment_model.dart';
import '../../services/borrowing_service.dart';
import '../../services/equipment_service.dart';
import '../../state/auth_provider.dart';
import '../../widgets/condition_badge.dart';
import '../../widgets/status_badge.dart';
import '../borrower/reservation_form_screen.dart';
import '../custodian/issue_equipment_screen.dart';
import '../custodian/return_equipment_screen.dart';
import 'equipment_detail_screen.dart';

class QrScannerScreen extends StatefulWidget {
  final AuthProvider authProvider;

  const QrScannerScreen({
    super.key,
    required this.authProvider,
  });

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  late MobileScannerController _controller;
  final EquipmentService _equipmentService = EquipmentService();
  final BorrowingService _borrowingService = BorrowingService();

  bool _isProcessing = false;
  bool _isTorchOn = false;
  String? _lastScannedCode;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final code = barcode.rawValue;
      if (code != null && code.trim().isNotEmpty) {
        _processCode(code.trim());
        break;
      }
    }
  }

  Future<void> _processCode(String rawCode) async {
    setState(() {
      _isProcessing = true;
      _lastScannedCode = rawCode;
    });

    try {
      final equipment = await _equipmentService.lookupByQrCode(rawCode);
      if (mounted) {
        _showEquipmentContextSheet(equipment);
      }
    } catch (e) {
      if (mounted) {
        _showNotFoundDialog(rawCode, e.toString());
      }
    }
  }

  void _showEquipmentContextSheet(EquipmentModel equipment) {
    final isBorrower = widget.authProvider.isBorrower;
    final isCustodian = widget.authProvider.isCustodianOrAdmin;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header: Asset Code & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.qr_code, size: 14, color: Color(0xFF475569)),
                        const SizedBox(width: 4),
                        Text(
                          equipment.assetCode,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E293B)),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: equipment.status),
                ],
              ),
              const SizedBox(height: 12),

              // Equipment Name
              Text(
                equipment.name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),

              // Details
              Row(
                children: [
                  ConditionBadge(condition: equipment.condition),
                  const SizedBox(width: 10),
                  const Icon(Icons.place_outlined, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      equipment.location,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // CONTEXTUAL ACTIONS BASED ON ROLE AND STATUS

              // For Borrowers:
              if (isBorrower) ...[
                if (widget.authProvider.currentUser?.isStudent == true && equipment.isFacultyOnly) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.statusOverdueBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.statusOverdueBorder),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.lock_outline, color: AppTheme.statusOverdueIcon, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'This high-value equipment is restricted to Faculty members only.',
                            style: TextStyle(fontSize: 12, color: AppTheme.statusOverdueText, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (equipment.canBeReserved) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReservationFormScreen(equipment: equipment),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: const Text('Reserve This Equipment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      'This equipment is currently "${equipment.status}". Direct reservations are closed until returned.',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EquipmentDetailScreen(
                          equipmentId: equipment.id,
                          initialEquipment: equipment,
                          authProvider: widget.authProvider,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('View Full Specifications'),
                ),
              ],

              // For Custodians/Admins:
              if (isCustodian) ...[
                if (equipment.status.toLowerCase() == 'available') ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => IssueEquipmentScreen(preselectedEquipment: equipment),
                        ),
                      );
                    },
                    icon: const Icon(Icons.outbox, size: 18),
                    label: const Text('Issue to Borrower Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ] else if (equipment.status.toLowerCase() == 'borrowed') ...[
                  ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      _findAndProcessReturn(equipment);
                    },
                    icon: const Icon(Icons.assignment_turned_in, size: 18),
                    label: const Text('Process Equipment Return'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EquipmentDetailScreen(
                          equipmentId: equipment.id,
                          initialEquipment: equipment,
                          authProvider: widget.authProvider,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('View Full Details & QR Label'),
                ),
              ],
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      setState(() {
        _isProcessing = false;
      });
    });
  }

  Future<void> _findAndProcessReturn(EquipmentModel equipment) async {
    try {
      final records = await _borrowingService.getBorrowings(status: 'Active');
      final match = records.where((r) => r.equipment?.id == equipment.id).toList();

      if (match.isNotEmpty && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReturnEquipmentScreen(record: match.first),
          ),
        );
      } else if (mounted) {
        // Fallback: check all borrowings including overdue
        final allRecords = await _borrowingService.getBorrowings();
        final anyMatch = allRecords.where((r) => r.equipment?.id == equipment.id && (r.isActive || r.isOverdue)).toList();
        if (anyMatch.isNotEmpty && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReturnEquipmentScreen(record: anyMatch.first),
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No active loan record found for this equipment.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error looking up loan: $e')),
        );
      }
    }
  }

  void _showNotFoundDialog(String code, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.search_off, color: AppTheme.primary, size: 24),
            SizedBox(width: 8),
            Text('Asset Not Found'),
          ],
        ),
        content: Text(
          'Asset code "$code" was not found in the university database.\n\n$message',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _isProcessing = false;
              });
            },
            child: const Text('Scan Again'),
          ),
        ],
      ),
    );
  }

  void _showManualInputDialog() {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Manual Asset Code Entry', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the university barcode or asset tag:\n(e.g. UNIV-EQ-2026-001 or UNIV-EQ-001)',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'UNIV-EQ-2026-001',
                prefixIcon: Icon(Icons.qr_code, size: 20),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final code = textController.text.trim();
              Navigator.pop(ctx);
              if (code.isNotEmpty) {
                _processCode(code);
              }
            },
            child: const Text('Lookup Asset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan QR'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(_isTorchOn ? Icons.flash_on : Icons.flash_off),
            tooltip: 'Toggle Flashlight',
            onPressed: () async {
              await _controller.toggleTorch();
              setState(() {
                _isTorchOn = !_isTorchOn;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            tooltip: 'Flip Camera',
            onPressed: () => _controller.switchCamera(),
          ),
          IconButton(
            icon: const Icon(Icons.keyboard),
            tooltip: 'Enter Code Manually',
            onPressed: _showManualInputDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Live Camera Stream
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),

          // Highlighting Overlay / Reticle
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isProcessing ? AppTheme.primaryLight : AppTheme.primary,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    spreadRadius: 1000,
                  ),
                ],
              ),
            ),
          ),

          // Bottom Prompt & Manual Button
          Positioned(
            left: 20,
            right: 20,
            bottom: 30,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isProcessing) ...[
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Looking up ${_lastScannedCode ?? 'asset'}...',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ] else ...[
                        const Icon(Icons.center_focus_strong, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        const Text(
                          'Align asset QR code within square frame',
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _showManualInputDialog,
                  icon: const Icon(Icons.edit_note, color: Colors.white, size: 18),
                  label: const Text(
                    'Having trouble? Enter asset code manually',
                    style: TextStyle(color: Colors.white, fontSize: 13, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
