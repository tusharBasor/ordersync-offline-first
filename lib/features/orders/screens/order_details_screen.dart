import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import '../providers/order_providers.dart';
import 'update_status_screen.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  // Build

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(orderNotifierProvider);
    final order = _findOrder(state.orders);

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: order == null
          ? const Center(child: Text('Order not found'))
          : _OrderDetailsBody(order: order),
      bottomNavigationBar: order == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UpdateStatusScreen(orderId: order.id),
                      ),
                    );
                  },
                  child: const Text('Update Status'),
                ),
              ),
            ),
    );
  }

  // Private Helpers

  Order? _findOrder(List<Order> orders) {
    for (final order in orders) {
      if (order.id == orderId) {
        return order;
      }
    }

    return null;
  }
}

// UI

class _OrderDetailsBody extends StatelessWidget {
  const _OrderDetailsBody({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _DetailTile(label: 'Order ID', value: order.id),
              _DetailTile(label: 'Customer Name', value: order.customerName),
              _DetailTile(label: 'Phone', value: order.phone),
              _DetailTile(label: 'Address', value: order.address),
              _DetailTile(
                label: 'Total Amount',
                value: 'Rs. ${order.totalAmount.toStringAsFixed(2)}',
              ),
              ListTile(
                title: const Text('Current Status'),
                trailing: _StatusChip(status: order.status),
              ),
              _DetailTile(
                label: 'Updated Time',
                value: _formatDateTime(order.updatedAt),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Utilities

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(label), subtitle: Text(value));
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
