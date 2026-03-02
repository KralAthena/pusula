import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage_service.dart';

final tenantIdProvider = FutureProvider<String>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final id = await storage.getTenantId();
  return id ?? '00000000-0000-0000-0000-000000000000';
});

final balanceProvider = FutureProvider.family<double, String>((
  ref,
  tenantId,
) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/tenants/$tenantId/balance');
  final balance = (response.data as Map<String, dynamic>)['balance'];
  return (balance as num).toDouble();
});

class TransactionItem {
  final String id;
  final String type;
  final double amount;
  final String category;
  final DateTime createdAt;

  TransactionItem({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.createdAt,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'EXPENSE',
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String? ?? 'General',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

final transactionsProvider =
    FutureProvider.family<List<TransactionItem>, String>((ref, tenantId) async {
      final dio = ref.watch(dioProvider);
      final response = await dio.get('/tenants/$tenantId/transactions');
      final list = response.data['transactions'] as List<dynamic>? ?? [];
      return list
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList();
    });

/// Invalidates balance and transactions so they refetch (e.g. after adding expense).
final homeRefreshProvider = Provider<void Function()>((ref) {
  return () {
    ref.invalidate(balanceProvider);
    ref.invalidate(transactionsProvider);
  };
});
