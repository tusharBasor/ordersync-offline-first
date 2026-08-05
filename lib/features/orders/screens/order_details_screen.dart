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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _SectionCard(
          title: 'Customer Information',
          children: [
            _DetailTile(label: 'Customer Name', value: order.customerName),
            _DetailTile(label: 'Phone', value: order.phone),
            _DetailTile(label: 'Address', value: order.address),
          ],
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Order Information',
          children: [
            _DetailTile(label: 'Order ID', value: _displayOrderId(order.id)),
            _DetailTile(
              label: 'Total Amount',
              value: _formatAmount(order.totalAmount),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Current Status'),
              trailing: _StatusChip(status: order.status),
            ),
            _DetailTile(
              label: 'Updated Time',
              value: _formatDateTime(order.updatedAt),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF111827),
            fontWeight: FontWeight.w600,
          ),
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
