import 'package:hive_flutter/hive_flutter.dart';

import '../constants.dart';

class HiveService {
  // Hive Configuration

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(AppConstants.ordersBox);
    await Hive.openBox<Map>(AppConstants.queueBox);
  }

  Box<Map> get _ordersBox => Hive.box<Map>(AppConstants.ordersBox);

  Box<Map> get _queueBox => Hive.box<Map>(AppConstants.queueBox);

  // Local Cache

  Future<void> saveOrders(List<Map<String, dynamic>> orders) async {
    await _ordersBox.clear();

    for (final order in orders) {
      final id = order['id']?.toString();
      if (id == null || id.isEmpty) {
        continue;
      }

      await _ordersBox.put(id, Map<String, dynamic>.from(order));
    }
  }

  List<Map<String, dynamic>> getOrders() {
    return _ordersBox.values.map(_toStringKeyMap).toList();
  }

  // Queue Operations

  Future<void> savePendingUpdate(Map<String, dynamic> update) async {
    await _queueBox.add(Map<String, dynamic>.from(update));
  }

  List<Map<String, dynamic>> getPendingUpdates() {
    return _queueBox.keys.map((key) {
      final update = _queueBox.get(key);
      final updateMap = _toStringKeyMap(update);

      return {...updateMap, AppConstants.queueKeyField: key};
    }).toList();
  }

  Future<void> removePendingUpdate(int queueKey) async {
    await _queueBox.delete(queueKey);
  }

  // Utilities

  Map<String, dynamic> _toStringKeyMap(Map<dynamic, dynamic>? value) {
    if (value == null) {
      return {};
    }

    return value.map((key, mapValue) => MapEntry(key.toString(), mapValue));
  }
}
