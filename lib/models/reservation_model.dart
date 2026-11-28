import '../utils/date_utils.dart';
import 'equipment_model.dart';
import 'user_model.dart';

/// Reservation model corresponding to reservations.Reservation & ReservationSerializer
class ReservationModel {
  final int id;
  final UserModel? borrower;
  final EquipmentModel? equipment;
  final DateTime requestedStartDate;
  final DateTime requestedEndDate;
  final String purpose;
  final String status; // 'Pending', 'Approved', 'Rejected', 'Cancelled'
  final String statusDisplay;
  final String? reviewNotes;
  final UserModel? reviewedBy;
  final String? reviewedAt;
  final String? createdAt;
  final String? updatedAt;

  ReservationModel({
    required this.id,
    this.borrower,
    this.equipment,
    required this.requestedStartDate,
    required this.requestedEndDate,
    required this.purpose,
    required this.status,
    required this.statusDisplay,
    this.reviewNotes,
    this.reviewedBy,
    this.reviewedAt,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isCancelled => status.toLowerCase() == 'cancelled';

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      borrower: json['borrower'] != null && json['borrower'] is Map<String, dynamic>
          ? UserModel.fromJson(json['borrower'])
          : null,
      equipment: json['equipment'] != null && json['equipment'] is Map<String, dynamic>
          ? EquipmentModel.fromJson(json['equipment'])
          : null,
      requestedStartDate: json['requested_start_date'] != null
          ? AppDateUtils.toLocal(json['requested_start_date'])
          : DateTime.now(),
      requestedEndDate: json['requested_end_date'] != null
          ? AppDateUtils.toLocal(json['requested_end_date'])
          : DateTime.now(),
      purpose: json['purpose'] ?? '',
      status: json['status'] ?? 'Pending',
      statusDisplay: json['status_display'] ?? json['status'] ?? 'Pending',
      reviewNotes: json['review_notes'],
      reviewedBy: json['reviewed_by'] != null && json['reviewed_by'] is Map<String, dynamic>
          ? UserModel.fromJson(json['reviewed_by'])
          : null,
      reviewedAt: json['reviewed_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'borrower': borrower?.toJson(),
      'equipment': equipment?.toJson(),
      'requested_start_date': requestedStartDate.toIso8601String(),
      'requested_end_date': requestedEndDate.toIso8601String(),
      'purpose': purpose,
      'status': status,
      'status_display': statusDisplay,
      'review_notes': reviewNotes,
      'reviewed_by': reviewedBy?.toJson(),
      'reviewed_at': reviewedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
