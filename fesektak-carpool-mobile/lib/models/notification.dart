class CustomNotification {
  String notifyingUser;
  String eventId;
  String type;
  DateTime? readAt;
  DateTime createdAt;
  CustomNotification({
    required this.notifyingUser,
    required this.eventId,
    required this.type,
    this.readAt,
    required this.createdAt,
  });
}
