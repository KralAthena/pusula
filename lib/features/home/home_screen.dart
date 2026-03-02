import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/network/dio_client.dart';
import '../../shared/glass_box.dart';
import '../auth/providers/auth_provider.dart';
import 'providers/home_data_provider.dart';

Future<void> _showSendReceiveDialog(
  BuildContext context,
  WidgetRef ref,
  String tenantId, {
  required bool isSend,
}) async {
  final amountController = TextEditingController();
  final noteController = TextEditingController();
  final dio = ref.read(dioProvider);
  final type = isSend ? 'EXPENSE' : 'INCOME';
  final category = isSend ? 'Send' : 'Receive';
  final title = isSend ? 'Para Gönder' : 'Para Al';
  final successMsg = isSend ? 'Gönderim kaydedildi.' : 'Giriş kaydedildi.';

  if (!context.mounted) return;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.backgroundDark,
      title: Text(title, style: const TextStyle(color: AppTheme.textBright)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Tutar (\$)',
              border: OutlineInputBorder(),
              hintText: '0.00',
            ),
            style: const TextStyle(color: AppTheme.textBright),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: 'Not (isteğe bağlı)',
              border: OutlineInputBorder(),
            ),
            style: const TextStyle(color: AppTheme.textBright),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'İptal',
            style: TextStyle(color: AppTheme.textMuted),
          ),
        ),
        FilledButton(
          onPressed: () {
            final amount = double.tryParse(
              amountController.text.replaceAll(',', '.'),
            );
            if (amount == null || amount <= 0) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(
                  content: Text('Geçerli bir tutar girin.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              return;
            }
            Navigator.of(ctx).pop(true);
          },
          style: FilledButton.styleFrom(
            backgroundColor: isSend ? AppTheme.neonPurple : AppTheme.neonBlue,
          ),
          child: Text(
            'Onayla',
            style: TextStyle(
              color: isSend ? AppTheme.textBright : AppTheme.backgroundDark,
            ),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  final amount = double.tryParse(amountController.text.replaceAll(',', '.'));
  if (amount == null || amount <= 0) return;

  try {
    await dio.post(
      '/tenants/$tenantId/events',
      data: {
        'type': type,
        'payload': {'amount': amount, 'category': category},
      },
    );
    ref.invalidate(balanceProvider(tenantId));
    ref.invalidate(transactionsProvider(tenantId));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(successMsg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.neonGreen,
      ),
    );
  } on DioException catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Hata: ${e.response?.data ?? e.message}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent,
      ),
    );
  }
}

Future<void> _exportCsv(
  BuildContext context,
  WidgetRef ref,
  String tenantId,
) async {
  final list = await ref.read(transactionsProvider(tenantId).future);
  const header = 'id,type,amount,category,createdAt';
  final rows = list
      .map(
        (t) =>
            '${t.id},${t.type},${t.amount},${t.category},${t.createdAt.toIso8601String()}',
      )
      .toList();
  final csv = [header, ...rows].join('\n');
  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.backgroundDark,
      title: const Text(
        'CSV Dışa Aktar',
        style: TextStyle(color: AppTheme.textBright),
      ),
      content: SingleChildScrollView(
        child: SelectableText(
          csv,
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text(
            'Kapat',
            style: TextStyle(color: AppTheme.neonBlue),
          ),
        ),
        FilledButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: csv));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('CSV panoya kopyalandı.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.of(ctx).pop();
          },
          style: FilledButton.styleFrom(backgroundColor: AppTheme.neonGreen),
          child: const Text(
            'Kopyala',
            style: TextStyle(color: AppTheme.backgroundDark),
          ),
        ),
      ],
    ),
  );
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantIdAsync = ref.watch(tenantIdProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: tenantIdAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.neonBlue),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Veri yüklenemedi: $e',
              style: const TextStyle(color: AppTheme.textMuted),
            ),
          ),
        ),
        data: (tenantId) => _HomeBody(tenantId: tenantId),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.tenantId});

  final String tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(balanceProvider(tenantId));
    final transactionsAsync = ref.watch(transactionsProvider(tenantId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(balanceProvider(tenantId));
        ref.invalidate(transactionsProvider(tenantId));
      },
      color: AppTheme.neonBlue,
      backgroundColor: AppTheme.glassWhite,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, ref),
              const SizedBox(height: 32),
              _buildMainBalanceCard(context, ref, balanceAsync, tenantId),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Son İşlemler",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 18,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _exportCsv(context, ref, tenantId),
                    icon: const Icon(
                      Icons.download,
                      size: 18,
                      color: AppTheme.neonBlue,
                    ),
                    label: const Text(
                      'CSV İndir',
                      style: TextStyle(color: AppTheme.neonBlue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTransactionList(context, transactionsAsync),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tekrar hoş geldin,",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              "Alex",
              style: Theme.of(
                context,
              ).textTheme.displayLarge?.copyWith(fontSize: 28),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
              icon: const Icon(Icons.brightness_6),
              color: AppTheme.neonBlue,
            ),
            GestureDetector(
              onTap: () => ref.read(authProvider.notifier).logout(),
              child: const CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.neonPurple,
                child: Icon(Icons.person, color: AppTheme.textBright),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainBalanceCard(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<double> balanceAsync,
    String tenantId,
  ) {
    return GlassBox(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Toplam Bakiye",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppTheme.textMuted),
              ),
              const Icon(
                Icons.account_balance_wallet,
                color: AppTheme.neonBlue,
              ),
            ],
          ),
          const SizedBox(height: 12),
          balanceAsync.when(
            loading: () => const SizedBox(
              height: 48,
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.neonBlue),
              ),
            ),
            error: (e, _) => Text(
              '—',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 40,
                color: AppTheme.textMuted,
              ),
            ),
            data: (balance) => Text(
              '\$${balance.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 40,
                color: AppTheme.neonGreen,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildActionBtn(
                  context,
                  "Gönder",
                  Icons.arrow_downward,
                  AppTheme.neonPurple,
                  onTap: () => _showSendReceiveDialog(
                    context,
                    ref,
                    tenantId,
                    isSend: true,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionBtn(
                  context,
                  "Al",
                  Icons.arrow_upward,
                  AppTheme.neonBlue,
                  onTap: () => _showSendReceiveDialog(
                    context,
                    ref,
                    tenantId,
                    isSend: false,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    String title,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    final child = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 16, color: color),
          ),
        ],
      ),
    );
    return GestureDetector(onTap: onTap, child: child);
  }

  Widget _buildTransactionList(
    BuildContext context,
    AsyncValue<List<TransactionItem>> transactionsAsync,
  ) {
    return transactionsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 24.0),
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.neonPurple),
        ),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.only(top: 16.0),
        child: Text(
          'İşlemler yüklenemedi',
          style: TextStyle(color: AppTheme.textMuted),
        ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            radius: 16,
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long,
                    size: 48,
                    color: AppTheme.textMuted.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Henüz işlem yok',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ortadaki + ile harcama ekleyebilirsiniz.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: list
              .map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GlassBox(
                    padding: const EdgeInsets.all(16),
                    radius: 16,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.neonPurple.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.receipt,
                            color: AppTheme.neonPurple,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _categoryTr(t.category),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatDate(t.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          t.type == 'INCOME'
                              ? '+\$${t.amount.toStringAsFixed(2)}'
                              : '-\$${t.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: t.type == 'INCOME'
                                ? AppTheme.neonGreen
                                : AppTheme.textBright,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return 'Bugün, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '${d.day}.${d.month}.${d.year}';
  }

  static String _categoryTr(String category) {
    const m = {
      'General': 'Genel',
      'Food': 'Yemek',
      'Transport': 'Ulaşım',
      'Rent': 'Kira',
      'Entertainment': 'Eğlence',
      'Send': 'Gönderim',
      'Receive': 'Alınan',
    };
    return m[category] ?? category;
  }
}
