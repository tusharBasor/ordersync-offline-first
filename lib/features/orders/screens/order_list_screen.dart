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
        title: const Text('Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(orderNotifierProvider.notifier).refreshOrders(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search orders',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _searchText = value);
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: _statusFilters.map((status) {
                return FilterChip(
                  label: Text(status),
                  selected: _selectedStatus == status,
                  onSelected: (_) {
                    setState(() => _selectedStatus = status);
                  },
                );
              }).toList(),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                state.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (state.isLoading && state.orders.isEmpty) ...[
              const SizedBox(height: 120),
              const Center(child: CircularProgressIndicator()),
            ] else if (orders.isEmpty) ...[
              const SizedBox(height: 120),
              const Center(child: Text('No orders found')),
            ] else ...[
              const SizedBox(height: 8),
              for (final order in orders) _OrderCard(order: order),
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

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(order.id),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.customerName),
              const SizedBox(height: 4),
              Text('Rs. ${order.totalAmount.toStringAsFixed(2)}'),
            ],
          ),
        ),
        trailing: _StatusChip(status: order.status),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailsScreen(orderId: order.id),
            ),
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status),
      backgroundColor: _statusColor(status),
      labelStyle: const TextStyle(color: Colors.white),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Delivered':
        return Colors.green;
      case 'Processing':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
