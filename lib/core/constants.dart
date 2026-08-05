class AppConstants {
  AppConstants._();

  static const String appName = 'OrderSync';

  // API Endpoints

  static const String apiBaseUrl = 'https://fake-ordersync-api.com';
  static const String ordersEndpoint = '/orders';

  // Hive Configuration

  static const String ordersBox = 'orders_box';
  static const String queueBox = 'queue_box';

  // Queue

  static const String queueKeyField = 'queueKey';

  // Order Statuses

  static const List<String> orderStatuses = [
    'Pending',
    'Processing',
    'Delivered',
    'Cancelled',
  ];

  // Timing

  static const Duration fakeNetworkDelay = Duration(milliseconds: 600);
}
