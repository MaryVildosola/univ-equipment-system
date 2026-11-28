/// Metrics and balance summary for mobile dashboard
class DashboardStatsModel {
  final int totalEquipment;
  final int activeEquipment;
  final int available;
  final int borrowed;
  final int reserved;
  final int overdue;
  final double utilizationRatePct;

  DashboardStatsModel({
    required this.totalEquipment,
    required this.activeEquipment,
    required this.available,
    required this.borrowed,
    required this.reserved,
    required this.overdue,
    required this.utilizationRatePct,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalEquipment: json['total_equipment'] ?? 0,
      activeEquipment: json['active_equipment'] ?? 0,
      available: json['available'] ?? 0,
      borrowed: json['borrowed'] ?? 0,
      reserved: json['reserved'] ?? 0,
      overdue: json['overdue'] ?? 0,
      utilizationRatePct: (json['utilization_rate_pct'] is num)
          ? (json['utilization_rate_pct'] as num).toDouble()
          : 0.0,
    );
  }
}
