import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:order_management/core/constants.dart';
import 'package:order_management/core/services/api_service.dart';
import 'package:order_management/core/services/connectivity_service.dart';
import 'package:order_management/core/services/hive_service.dart';
import 'package:order_management/features/orders/repository/order_repository.dart';

void main() {
  group('OrderRepository', () {
    test('updates local order and creates queue item when offline', () async {
      final hiveService = _FakeHiveService(orders: [_orderMap()]);
      final repository = _createRepository(
        hiveService: hiveService,
        isConnected: false,
      );

      await repository.updateOrderStatus(orderId: 'ORD-1', status: 'Delivered');

      final cachedOrder = hiveService.getOrders().first;
      final queuedUpdate = hiveService.getPendingUpdates().first;

      expect(cachedOrder['status'], 'Delivered');
      expect(cachedOrder['updatedAt'], isNot(_orderMap()['updatedAt']));
      expect(hiveService.getPendingUpdates(), hasLength(1));
      expect(queuedUpdate['orderId'], 'ORD-1');
      expect(queuedUpdate['status'], 'Delivered');
    });

    test('syncs queued updates and removes successful entries', () async {
      final hiveService = _FakeHiveService(
        queuedUpdates: [
          _queueMap(orderId: 'ORD-1', status: 'Processing'),
          _queueMap(orderId: 'ORD-2', status: 'Delivered'),
        ],
      );
      final apiService = _FakeApiService();
      final repository = _createRepository(
        apiService: apiService,
        hiveService: hiveService,
      );

      await repository.syncPendingUpdates();

      expect(apiService.updatedOrderIds, ['ORD-1', 'ORD-2']);
      expect(hiveService.getPendingUpdates(), isEmpty);
    });

    test('keeps failed queue entries and removes successful entries', () async {
      final hiveService = _FakeHiveService(
        queuedUpdates: [
          _queueMap(orderId: 'ORD-1', status: 'Processing'),
          _queueMap(orderId: 'ORD-2', status: 'Delivered'),
        ],
      );
      final apiService = _FakeApiService(failedOrderIds: {'ORD-1'});
      final repository = _createRepository(
        apiService: apiService,
        hiveService: hiveService,
      );

      await repository.syncPendingUpdates();

      final pendingUpdates = hiveService.getPendingUpdates();

      expect(apiService.updatedOrderIds, ['ORD-1', 'ORD-2']);
      expect(pendingUpdates, hasLength(1));
      expect(pendingUpdates.first['orderId'], 'ORD-1');
    });

    test('returns cached orders when offline', () async {
      final apiService = _FakeApiService(remoteOrders: [_remoteOrderMap()]);
      final repository = _createRepository(
        apiService: apiService,
        hiveService: _FakeHiveService(orders: [_orderMap()]),
        isConnected: false,
      );

      final orders = await repository.getOrders();

      expect(orders, hasLength(1));
      expect(orders.first.id, 'ORD-1');
      expect(orders.first.status, 'Pending');
      expect(apiService.getOrdersCallCount, 0);
    });

    test('fetches remote orders and saves them locally when online', () async {
      final hiveService = _FakeHiveService(orders: [_orderMap()]);
      final repository = _createRepository(
        apiService: _FakeApiService(remoteOrders: [_remoteOrderMap()]),
        hiveService: hiveService,
      );

      final orders = await repository.getOrders();
      final cachedOrders = hiveService.getOrders();

      expect(orders, hasLength(1));
      expect(orders.first.id, 'ORD-2');
      expect(orders.first.status, 'Delivered');
      expect(cachedOrders, hasLength(1));
      expect(cachedOrders.first['id'], 'ORD-2');
      expect(cachedOrders.first['status'], 'Delivered');
    });

    test('returns synced statuses after queue sync and refresh', () async {
      final hiveService = _FakeHiveService(
        orders: [_orderMap()],
        queuedUpdates: [_queueMap(orderId: 'ORD-1', status: 'Delivered')],
      );
      final apiService = _FakeApiService(remoteOrders: [_orderMap()]);
      final repository = _createRepository(
        apiService: apiService,
        hiveService: hiveService,
      );

      await repository.syncPendingUpdates();
      final orders = await repository.getOrders();

      expect(hiveService.getPendingUpdates(), isEmpty);
      expect(orders.first.status, 'Delivered');
      expect(orders.first.updatedAt, DateTime.parse('2026-08-05T10:00:00.000'));
    });
  });
}

OrderRepository _createRepository({
  _FakeApiService? apiService,
  _FakeHiveService? hiveService,
  bool isConnected = true,
}) {
  return OrderRepository(
    apiService: apiService ?? _FakeApiService(),
    hiveService: hiveService ?? _FakeHiveService(),
    connectivityService: _FakeConnectivityService(isConnected),
  );
}

Map<String, dynamic> _orderMap({
  String id = 'ORD-1',
  String status = 'Pending',
}) {
  return {
    'id': id,
    'customerName': 'Rahul Sharma',
    'phone': '9876543210',
    'address': 'MG Road, Bengaluru',
    'status': status,
    'totalAmount': 1499.0,
    'updatedAt': '2026-08-05T09:00:00.000',
  };
}

Map<String, dynamic> _remoteOrderMap() {
  return {
    'id': 'ORD-2',
    'customerName': 'Priya Mehta',
    'phone': '9876501234',
    'address': 'Andheri West, Mumbai',
    'status': 'Delivered',
    'totalAmount': 2499.0,
    'updatedAt': '2026-08-05T11:00:00.000',
  };
}

Map<String, dynamic> _queueMap({
  required String orderId,
  required String status,
}) {
  return {
    'orderId': orderId,
    'status': status,
    'updatedAt': '2026-08-05T10:00:00.000',
  };
}

class _FakeApiService extends ApiService {
  _FakeApiService({
    List<Map<String, dynamic>>? remoteOrders,
    Set<String>? failedOrderIds,
  }) : _remoteOrders = [
         for (final order in remoteOrders ?? <Map<String, dynamic>>[])
           Map<String, dynamic>.from(order),
       ],
       _failedOrderIds = failedOrderIds ?? {};

  final List<Map<String, dynamic>> _remoteOrders;
  final Set<String> _failedOrderIds;
  final List<String> updatedOrderIds = [];
  int getOrdersCallCount = 0;

  @override
  Future<List<Map<String, dynamic>>> getOrders() async {
    getOrdersCallCount++;
    return [
      for (final order in _remoteOrders) Map<String, dynamic>.from(order),
    ];
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
    DateTime? updatedAt,
  }) async {
    updatedOrderIds.add(orderId);

    if (_failedOrderIds.contains(orderId)) {
      throw Exception('Update failed');
    }

    final orderIndex = _remoteOrders.indexWhere(
      (order) => order['id'] == orderId,
    );

    if (orderIndex == -1) {
      _remoteOrders.add(_orderMap(id: orderId, status: status));
    } else {
      _remoteOrders[orderIndex] = {
        ..._remoteOrders[orderIndex],
        'status': status,
        'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
      };
    }
  }
}

class _FakeHiveService extends HiveService {
  _FakeHiveService({
    List<Map<String, dynamic>>? orders,
    List<Map<String, dynamic>>? queuedUpdates,
  }) {
    if (orders != null) {
      _orders.addAll(orders.map(Map<String, dynamic>.from));
    }

    if (queuedUpdates != null) {
      for (final update in queuedUpdates) {
        _queue[_nextQueueKey++] = Map<String, dynamic>.from(update);
      }
    }
  }

  final List<Map<String, dynamic>> _orders = [];
  final Map<int, Map<String, dynamic>> _queue = {};
  int _nextQueueKey = 0;

  @override
  Future<void> saveOrders(List<Map<String, dynamic>> orders) async {
    _orders
      ..clear()
      ..addAll(orders.map(Map<String, dynamic>.from));
  }

  @override
  List<Map<String, dynamic>> getOrders() {
    return [for (final order in _orders) Map<String, dynamic>.from(order)];
  }

  @override
  Future<void> savePendingUpdate(Map<String, dynamic> update) async {
    _queue[_nextQueueKey++] = Map<String, dynamic>.from(update);
  }

  @override
  List<Map<String, dynamic>> getPendingUpdates() {
    return _queue.entries.map((entry) {
      return {
        ...Map<String, dynamic>.from(entry.value),
        AppConstants.queueKeyField: entry.key,
      };
    }).toList();
  }

  @override
  Future<void> removePendingUpdate(int queueKey) async {
    _queue.remove(queueKey);
  }
}

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService(this.connected);

  final bool connected;

  @override
  Future<bool> isConnected() async {
    return connected;
  }

  @override
  Stream<bool> onConnectivityChanged() {
    return Stream.value(connected);
  }
}
