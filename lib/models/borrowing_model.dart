import '../utils/date_utils.dart';
import 'equipment_model.dart';
import 'user_model.dart';

/// Borrowing issuance and return tracking corresponding to reservations.BorrowingRecord
class BorrowingRecordModel {
  final int id;
  final int? reservationId;
  final EquipmentModel? equipment;
  final UserModel? borrower;
  final UserModel? issuedBy;
  final DateTime? issuedAt;
  final DateTime? expectedReturnDate;
  final String conditionOnRelease; // 'Good', 'Fair', 'Damaged', 'Under Maintenance'
  final String? releaseNotes;
  final DateTime? returnedAt;
  final UserModel? returnedByCustodian;
  final String? conditionOnReturn;
  final String? returnNotes;
  final String status; // 'Active', 'Returned', 'Overdue'
  final String statusDisplay;
  final bool isOverdue;
  final String? timeRemainingOrOverdue;
  final String? createdAt;
  final String? updatedAt;

  BorrowingRecordModel({
    required this.id,
    this.reservationId,
    this.equipment,
    this.borrower,
    this.issuedBy,
    this.issuedAt,
    this.expectedReturnDate,
    required this.conditionOnRelease,
    this.releaseNotes,
    this.returnedAt,
    this.returnedByCustodian,
    this.conditionOnReturn,
    this.returnNotes,
    required this.status,
    required this.statusDisplay,
    required this.isOverdue,
    this.timeRemainingOrOverdue,
    this.createdAt,
    this.updatedAt,
  });

  bool get isActive => status.toLowerCase() == 'active';
  bool get isReturned => status.toLowerCase() == 'returned';

  factory BorrowingRecordModel.fromJson(Map<String, dynamic> json) {
    int? resId;
    if (json['reservation'] is int) {
      resId = json['reservation'];
    } else if (json['reservation'] is Map<String, dynamic>) {
      resId = json['reservation']['id'];
    }

    return BorrowingRecordModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      reservationId: resId,
      equipment: json['equipment'] != null && json['equipment'] is Map<String, dynamic>
          ? EquipmentModel.fromJson(json['equipment'])
          : null,
      borrower: json['borrower'] != null && json['borrower'] is Map<String, dynamic>
          ? UserModel.fromJson(json['borrower'])
          : null,
      issuedBy: json['issued_by'] != null && json['issued_by'] is Map<String, dynamic>
          ? UserModel.fromJson(json['issued_by'])
          : null,
      issuedAt: json['issued_at'] != null ? AppDateUtils.toLocal(json['issued_at']) : null,
      expectedReturnDate: json['expected_return_date'] != null
          ? AppDateUtils.toLocal(json['expected_return_date'])
          : null,
      conditionOnRelease: json['condition_on_release'] ?? 'Good',
      releaseNotes: json['release_notes'],
      returnedAt: json['returned_at'] != null ? AppDateUtils.toLocal(json['returned_at']) : null,
      returnedByCustodian: json['returned_by_custodian'] != null && json['returned_by_custodian'] is Map<String, dynamic>
          ? UserModel.fromJson(json['returned_by_custodian'])
          : null,
      conditionOnReturn: json['condition_on_return'],
      returnNotes: json['return_notes'],
      status: json['status'] ?? 'Active',
      statusDisplay: json['status_display'] ?? json['status'] ?? 'Active',
      isOverdue: json['is_overdue'] ?? false,
      timeRemainingOrOverdue: json['time_remaining_or_overdue'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reservation': reservationId,
      'equipment': equipment?.toJson(),
      'borrower': borrower?.toJson(),
      'issued_by': issuedBy?.toJson(),
      'issued_at': issuedAt?.toIso8601String(),
      'expected_return_date': expectedReturnDate?.toIso8601String(),
      'condition_on_release': conditionOnRelease,
      'release_notes': releaseNotes,
      'returned_at': returnedAt?.toIso8601String(),
      'returned_by_custodian': returnedByCustodian?.toJson(),
      'condition_on_return': conditionOnReturn,
      'return_notes': returnNotes,
      'status': status,
      'status_display': statusDisplay,
      'is_overdue': isOverdue,
      'time_remaining_or_overdue': timeRemainingOrOverdue,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
