import '../../../core/constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/services/hive_service.dart';
import '../models/order.dart';
import '../models/queued_status_update.dart';

class OrderRepository {
  const OrderRepository({
    required ApiService apiService,
    required HiveService hiveService,
    required ConnectivityService connectivityService,
  }) : _apiService = apiService,
       _hiveService = hiveService,
       _connectivityService = connectivityService;

  final ApiService _apiService;
  final HiveService _hiveService;
  final ConnectivityService _connectivityService;

  // Local Cache

  Future<List<Order>> getOrders() async {
    final cachedOrders = getCachedOrders();
    final hasInternet = await _connectivityService.isConnected();

    if (!hasInternet) {
      return cachedOrders;
    }

    try {
      final orderMaps = await _apiService.getOrders();
      final mergedOrders = _mergePendingUpdates(orderMaps);
      await _hiveService.saveOrders(mergedOrders);
      return mergedOrders.map(Order.fromMap).toList();
    } catch (_) {
      if (cachedOrders.isNotEmpty) {
        return cachedOrders;
      }

      rethrow;
    }
  }

  List<Order> getCachedOrders() {
    return _hiveService.getOrders().map(Order.fromMap).toList();
  }

  Order? getOrderById(String id) {
    for (final order in getCachedOrders()) {
      if (order.id == id) {
        return order;
      }
    }

    return null;
  }

  // Status Updates

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    final updatedAt = DateTime.now();
    final orders = getCachedOrders();
    final orderIndex = orders.indexWhere((order) => order.id == orderId);

    if (orderIndex == -1) {
      throw Exception('Order not found');
    }

    orders[orderIndex] = orders[orderIndex].copyWith(
      status: status,
      updatedAt: updatedAt,
    );

    await _hiveService.saveOrders(
      orders.map((order) => order.toMap()).toList(),
    );

    final hasInternet = await _connectivityService.isConnected();

    if (hasInternet) {
      await _apiService.updateOrderStatus(
        orderId: orderId,
        status: status,
        updatedAt: updatedAt,
      );
      return;
    }

    final pendingUpdate = QueuedStatusUpdate(
      orderId: orderId,
      status: status,
      updatedAt: updatedAt,
    );

    await _hiveService.savePendingUpdate(pendingUpdate.toMap());
  }

  // Sync Logic

  Future<void> syncPendingUpdates() async {
    final hasInternet = await _connectivityService.isConnected();

    if (!hasInternet) {
      return;
    }

    final pendingUpdates = _hiveService.getPendingUpdates();

    for (final updateMap in pendingUpdates) {
      final queueKey = updateMap[AppConstants.queueKeyField];
      final update = QueuedStatusUpdate.fromMap(updateMap);

      try {
        await _apiService.updateOrderStatus(
          orderId: update.orderId,
          status: update.status,
          updatedAt: update.updatedAt,
        );

        if (queueKey is int) {
          await _hiveService.removePendingUpdate(queueKey);
        }
      } catch (_) {
        continue;
      }
    }
  }

  // Private Helpers

  List<Map<String, dynamic>> _mergePendingUpdates(
    List<Map<String, dynamic>> orderMaps,
  ) {
    final mergedOrders = orderMaps
        .map((order) => Map<String, dynamic>.from(order))
        .toList();
    final pendingUpdates = _hiveService.getPendingUpdates();

    for (final updateMap in pendingUpdates) {
      final update = QueuedStatusUpdate.fromMap(updateMap);
      final orderIndex = mergedOrders.indexWhere(
        (order) => order['id'] == update.orderId,
      );

      if (orderIndex == -1) {
        continue;
      }

      final remoteUpdatedAt = _readUpdatedAt(mergedOrders[orderIndex]);
      if (remoteUpdatedAt.isAfter(update.updatedAt)) {
        continue;
      }

      mergedOrders[orderIndex] = {
        ...mergedOrders[orderIndex],
        'status': update.status,
        'updatedAt': update.updatedAt.toIso8601String(),
      };
    }

    return mergedOrders;
  }

  DateTime _readUpdatedAt(Map<String, dynamic> orderMap) {
    final value = orderMap['updatedAt'];

    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }
}
