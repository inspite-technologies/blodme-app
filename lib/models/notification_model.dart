class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final String? requestId;
  final String? donorId;
  final String? type; // "blood_request" or "donor_response"
  final Map<String, dynamic>? data; // Store full payload
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.requestId,
    this.donorId,
    this.type,
    this.data,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      requestId: json['requestId'],
      donorId: json['donorId'],
      type: json['type'],
      data: json, // Store the full JSON
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
      'requestId': requestId,
      'donorId': donorId,
      'type': type,
      'data': data,
      'isRead': isRead,
    };
  }
}
