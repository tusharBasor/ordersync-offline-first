class QueuedStatusUpdate {
  const QueuedStatusUpdate({
    required this.orderId,
    required this.status,
    required this.updatedAt,
  });

  final String orderId;
  final String status;
  final DateTime updatedAt;

  factory QueuedStatusUpdate.fromMap(Map<String, dynamic> map) {
    return QueuedStatusUpdate(
      orderId: map['orderId']?.toString() ?? '',
      status: map['status']?.toString() ?? '',
      updatedAt: _readDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'status': status,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static DateTime _readDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
  }
}
