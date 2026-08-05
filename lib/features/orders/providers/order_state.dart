import '../models/order.dart';

class OrderState {
  const OrderState({
    required this.orders,
    required this.isLoading,
    required this.isSyncing,
    this.errorMessage,
  });

  factory OrderState.initial() {
    return const OrderState(orders: [], isLoading: false, isSyncing: false);
  }

  final List<Order> orders;
  final bool isLoading;
  final bool isSyncing;
  final String? errorMessage;

  OrderState copyWith({
    List<Order>? orders,
    bool? isLoading,
    bool? isSyncing,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}
