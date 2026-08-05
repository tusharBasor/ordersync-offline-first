import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/providers/order_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // Build

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(orderNotifierProvider);
    final pendingCount = ref
        .watch(hiveServiceProvider)
        .getPendingUpdates()
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const ListTile(
                  title: Text('App Version'),
                  subtitle: Text('1.0.0'),
                ),
                ListTile(
                  title: const Text('Pending Queue Count'),
                  subtitle: Text(pendingCount.toString()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: orderState.isSyncing
                  ? null
                  : () => _syncNow(context, ref),
              child: orderState.isSyncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Sync Now'),
            ),
          ),
        ],
      ),
    );
  }

  // Actions

  Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    await ref.read(orderNotifierProvider.notifier).syncPendingUpdates();

    if (!context.mounted) {
      return;
    }

    final errorMessage = ref.read(orderNotifierProvider).errorMessage;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorMessage ?? 'Sync Completed')));
  }
}
