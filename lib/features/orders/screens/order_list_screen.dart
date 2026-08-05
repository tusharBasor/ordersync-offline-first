import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/screens/settings_screen.dart';
import '../models/order.dart';
import '../providers/order_providers.dart';
import 'order_details_screen.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  String _searchText = '';
  String _selectedStatus = 'All';

  final List<String> _statusFilters = const [
    'All',
    'Pending',
    'Processing',
    'Delivered',
  ];

  // Lifecycle

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(orderNotifierProvider);
      if (state.orders.isEmpty && !state.isLoading) {
        ref.read(orderNotifierProvider.notifier).loadOrders();
      }
    });
  }

  // Build

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderNotifierProvider);
    final orders = _filterOrders(state.orders);

    return Scaffold(
      appBar: AppBar(
        title: _AppBarTitle(orderCount: state.orders.length),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(orderNotifierProvider.notifier).refreshOrders(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search customer or order ID',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() => _searchText = value);
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _statusFilters.map((status) {
                final selected = _selectedStatus == status;

                return FilterChip(
                  label: Text(status),
                  selected: selected,
                  selectedColor: Theme.of(context).colorScheme.primary,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF374151),
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : const Color(0xFFE5E7EB),
                  ),
                  onSelected: (_) {
                    setState(() => _selectedStatus = status);
                  },
                );
              }).toList(),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 16),
              _ErrorCard(message: state.errorMessage!),
            ],
            if (state.isLoading && state.orders.isEmpty) ...[
              const SizedBox(height: 16),
              const _LoadingCards(),
            ] else if (orders.isEmpty) ...[
              const SizedBox(height: 56),
              const _EmptyState(),
            ] else ...[
              const SizedBox(height: 16),
              for (final order in orders) ...[
                _OrderCard(order: order),
                const SizedBox(height: 12),
              ],
            ],
          ],
        ),
      ),
    );
  }

  // Private Helpers

  List<Order> _filterOrders(List<Order> orders) {
    final query = _searchText.trim().toLowerCase();

    return orders.where((order) {
      final matchesSearch =
          query.isEmpty ||
          order.id.toLowerCase().contains(query) ||
          order.customerName.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == 'All' || order.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }
}

// UI

class _AppBarTitle extends StatelessWidget {
  const _AppBarTitle({required this.orderCount});

  final int orderCount;

  @override
  Widget build(BuildContext context) {
    final subtitle = orderCount == 1 ? '1 Order' : '$orderCount Orders';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Orders'),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailsScreen(orderId: order.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _displayOrderId(order.id),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _StatusChip(status: order.status),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                order.customerName,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                order.phone,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _CardMetric(
                      label: 'Order Amount',
                      value: _formatAmount(order.totalAmount),
                    ),
                  ),
                  Expanded(
                    child: _CardMetric(
                      label: 'Last Updated',
                      value: _formatDateTime(order.updatedAt),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardMetric extends StatelessWidget {
  const _CardMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _LoadingCards extends StatelessWidget {
  const _LoadingCards();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _PlaceholderLine(width: 120, height: 18),
                  SizedBox(height: 14),
                  _PlaceholderLine(width: 180),
                  SizedBox(height: 10),
                  _PlaceholderLine(width: 140),
                  SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: _PlaceholderLine(width: double.infinity)),
                      SizedBox(width: 16),
                      Expanded(child: _PlaceholderLine(width: double.infinity)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _PlaceholderLine extends StatelessWidget {
  const _PlaceholderLine({required this.width, this.height = 14});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No Orders Found',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Orders will appear here once available.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = _statusColors(status);

    return Chip(
      label: Text(status),
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
      backgroundColor: colors.background,
      labelStyle: TextStyle(
        color: colors.foreground,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

({Color background, Color foreground}) _statusColors(String status) {
  switch (status) {
    case 'Delivered':
      return (
        background: const Color(0xFFD1FAE5),
        foreground: const Color(0xFF047857),
      );
    case 'Processing':
      return (
        background: const Color(0xFFFFEDD5),
        foreground: const Color(0xFFC2410C),
      );
    default:
      return (
        background: const Color(0xFFE5E7EB),
        foreground: const Color(0xFF4B5563),
      );
  }
}

String _displayOrderId(String id) {
  return 'Order #${id.replaceFirst('ORD-', '')}';
}

String _formatAmount(double amount) {
  return '\u20B9${amount.toStringAsFixed(0)}';
}

String _formatDateTime(DateTime value) {
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');

  return '$day/$month/$year $hour:$minute';
}
