import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import '../providers/order_providers.dart';

class UpdateStatusScreen extends ConsumerWidget {
  const UpdateStatusScreen({super.key, required this.orderId});

  final String orderId;

  // Build

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(orderNotifierProvider);
    final order = _findOrder(state.orders);

    return Scaffold(
      appBar: AppBar(title: const Text('Update Status')),
      body: order == null
          ? const Center(child: Text('Order not found'))
          : _UpdateStatusBody(order: order),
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

class _UpdateStatusBody extends ConsumerWidget {
  const _UpdateStatusBody({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const statuses = ['Pending', 'Processing', 'Delivered'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: const Text('Current Status'),
            trailing: _StatusChip(status: order.status),
          ),
        ),
        const SizedBox(height: 16),
        for (final status in statuses) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _updateStatus(context, ref, status),
              child: Text(status),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  // Actions

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref,
    String status,
  ) async {
    await ref
        .read(orderNotifierProvider.notifier)
        .updateStatus(order.id, status);

    if (!context.mounted) {
      return;
    }

    final errorMessage = ref.read(orderNotifierProvider).errorMessage;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorMessage ?? 'Status Updated')));

    if (errorMessage == null) {
      Navigator.pop(context);
    }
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
