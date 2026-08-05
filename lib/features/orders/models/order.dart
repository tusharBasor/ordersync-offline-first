class Order {
  const Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.status,
    required this.totalAmount,
    required this.updatedAt,
  });

  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String status;
  final double totalAmount;
  final DateTime updatedAt;

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      status: map['status']?.toString() ?? '',
      totalAmount: _readDouble(map['totalAmount']),
      updatedAt: _readDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'status': status,
      'totalAmount': totalAmount,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Order copyWith({
    String? id,
    String? customerName,
    String? phone,
    String? address,
    String? status,
    double? totalAmount,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime _readDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
  }
}
