/// In-app notification item corresponding to NotificationSerializer
class NotificationModel {
  final int id;
  final int recipient;
  final String title;
  final String message;
  final String notificationType;
  final bool isRead;
  final String? actionUrl;
  final String? createdAt;

  NotificationModel({
    required this.id,
    required this.recipient,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.isRead,
    this.actionUrl,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      recipient: json['recipient'] is int ? json['recipient'] : int.tryParse(json['recipient'].toString()) ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      notificationType: json['notification_type'] ?? 'info',
      isRead: json['is_read'] ?? false,
      actionUrl: json['action_url'],
      createdAt: json['created_at'],
    );
  }
}
