import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/api_service.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/services/hive_service.dart';
import '../repository/order_repository.dart';
import 'order_notifier.dart';
import 'order_state.dart';

// Providers

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(
    apiService: ref.read(apiServiceProvider),
    hiveService: ref.read(hiveServiceProvider),
    connectivityService: ref.read(connectivityServiceProvider),
  );
});

final orderNotifierProvider = StateNotifierProvider<OrderNotifier, OrderState>((
  ref,
) {
  return OrderNotifier(ref.read(orderRepositoryProvider));
});
