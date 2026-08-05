import 'package:dio/dio.dart';

import '../constants.dart';

class ApiService {
  // API Client

  ApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConstants.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  // Session Data

  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'ORD-1001',
      'customerName': 'Rahul Sharma',
      'phone': '9876543210',
      'address': 'MG Road, Bengaluru',
      'status': 'Pending',
      'totalAmount': 1499.0,
      'updatedAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'ORD-1002',
      'customerName': 'Priya Mehta',
      'phone': '9876501234',
      'address': 'Andheri West, Mumbai',
      'status': 'Processing',
      'totalAmount': 2499.0,
      'updatedAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'ORD-1003',
      'customerName': 'Sana Khan',
      'phone': '9123456780',
      'address': 'Salt Lake, Kolkata',
      'status': 'Delivered',
      'totalAmount': 1899.0,
      'updatedAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'ORD-1004',
      'customerName': 'Neha Gupta',
      'phone': '9988776655',
      'address': 'Civil Lines, Delhi',
      'status': 'Processing',
      'totalAmount': 1249.0,
      'updatedAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'ORD-1005',
      'customerName': 'Amit Verma',
      'phone': '9123456780',
      'address': 'Salt Lake, Kolkata',
      'status': 'Pending',
      'totalAmount': 899.0,
      'updatedAt': DateTime.now().toIso8601String(),
    },
  ];

  Dio get client => _dio;

  // Public Methods

  Future<List<Map<String, dynamic>>> getOrders() async {
    await Future.delayed(AppConstants.fakeNetworkDelay);

    return _orders.map((order) => Map<String, dynamic>.from(order)).toList();
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
    DateTime? updatedAt,
  }) async {
    await Future.delayed(AppConstants.fakeNetworkDelay);

    final orderIndex = _orders.indexWhere((order) => order['id'] == orderId);

    if (orderIndex == -1) {
      throw Exception('Order not found');
    }

    _orders[orderIndex] = {
      ..._orders[orderIndex],
      'status': status,
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }
}
