import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import '../providers/order_providers.dart';

class UpdateStatusScreen extends ConsumerStatefulWidget {
  const UpdateStatusScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<UpdateStatusScreen> createState() => _UpdateStatusScreenState();
}

class _UpdateStatusScreenState extends ConsumerState<UpdateStatusScreen> {
  String? _selectedStatus;

  // Build

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderNotifierProvider);
    final order = _findOrder(state.orders);
    final selectedStatus = _selectedStatus ?? order?.status;

    return Scaffold(
      appBar: AppBar(title: const Text('Update Status')),
      body: order == null
          ? const Center(child: Text('Order not found'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _CurrentStatusCard(order: order),
                const SizedBox(height: 16),
                Card(
                  child: RadioGroup<String>(
                    groupValue: selectedStatus,
                    onChanged: (value) {
                      setState(() => _selectedStatus = value);
                    },
                    child: Column(
                      children: [
                        for (final status in const [
                          'Pending',
                          'Processing',
                          'Delivered',
                        ])
                          RadioListTile<String>(
                            value: status,
                            title: Text(status),
                            secondary: _StatusChip(status: status),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: order == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: selectedStatus == null
                      ? null
                      : () => _updateStatus(order, selectedStatus),
                  child: const Text('Save Status'),
                ),
              ),
            ),
    );
  }

  // Actions

  Future<void> _updateStatus(Order order, String status) async {
    await ref
        .read(orderNotifierProvider.notifier)
        .updateStatus(order.id, status);

    if (!mounted) {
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

  // Private Helpers

  Order? _findOrder(List<Order> orders) {
    for (final order in orders) {
      if (order.id == widget.orderId) {
        return order;
      }
    }

    return null;
  }
}

// UI

class _CurrentStatusCard extends StatelessWidget {
  const _CurrentStatusCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayOrderId(order.id),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Current status',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            _StatusChip(status: order.status),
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
