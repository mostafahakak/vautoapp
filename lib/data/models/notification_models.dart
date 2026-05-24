class UserNotificationData {
  final int id;
  final String kind;
  final String title;
  final String body;
  final int? bookingId;
  final String? readAt;
  final String? createdAt;

  UserNotificationData({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.bookingId,
    this.readAt,
    this.createdAt,
  });

  factory UserNotificationData.fromJson(Map<String, dynamic> json) {
    int? bid;
    final rawBid = json['booking_id'];
    if (rawBid != null) {
      if (rawBid is int) {
        bid = rawBid;
      } else {
        bid = int.tryParse(rawBid.toString());
      }
    }
    return UserNotificationData(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      kind: json['kind']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      bookingId: bid,
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  bool get isRead => readAt != null && readAt!.isNotEmpty;
}
