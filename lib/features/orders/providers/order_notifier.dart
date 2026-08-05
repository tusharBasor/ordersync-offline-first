import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import '../repository/order_repository.dart';
import 'order_state.dart';

class OrderNotifier extends StateNotifier<OrderState> {
  OrderNotifier(this._repository) : super(OrderState.initial());

  final OrderRepository _repository;

  // Actions

  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, clearErrorMessage: true);

    try {
      final cachedOrders = _repository.getCachedOrders();
      if (cachedOrders.isNotEmpty) {
        state = state.copyWith(orders: cachedOrders);
      }

      final orders = await _repository.getOrders();
      state = state.copyWith(orders: orders, isLoading: false);
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> refreshOrders() async {
    await loadOrders();
  }

  Future<void> updateStatus(String orderId, String status) async {
    state = state.copyWith(clearErrorMessage: true);

    try {
      final updatedOrders = state.orders.map((order) {
        if (order.id != orderId) {
          return order;
        }

        return order.copyWith(status: status, updatedAt: DateTime.now());
      }).toList();

      state = state.copyWith(orders: updatedOrders);

      await _repository.updateOrderStatus(orderId: orderId, status: status);
      final orders = _repository.getCachedOrders();
      state = state.copyWith(orders: orders);
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> syncPendingUpdates() async {
    state = state.copyWith(isSyncing: true, clearErrorMessage: true);

    try {
      await _repository.syncPendingUpdates();
      state = state.copyWith(isSyncing: false);
    } catch (error) {
      state = state.copyWith(isSyncing: false, errorMessage: error.toString());
    }
  }

  Order? getOrderById(String id) {
    for (final order in state.orders) {
      if (order.id == id) {
        return order;
      }
    }

    return null;
  }
}
