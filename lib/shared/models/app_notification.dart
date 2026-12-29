enum NotificationType {
  reminder,
  paymentSuccess,
  paymentRejected,
  info;

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NotificationType.info,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.type,
    required this.isUnread,
    this.orderId,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final NotificationType type;
  final bool isUnread;
  final String? orderId;

  AppNotification copyWith({bool? isUnread}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeLabel: timeLabel,
      type: type,
      isUnread: isUnread ?? this.isUnread,
      orderId: orderId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timeLabel': timeLabel,
        'type': type.name,
        'isUnread': isUnread,
        'orderId': orderId,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        timeLabel: json['timeLabel'] as String,
        type: NotificationType.fromString(json['type'] as String),
        isUnread: (json['isUnread'] as bool?) ?? false,
        orderId: json['orderId'] as String?,
      );
}
