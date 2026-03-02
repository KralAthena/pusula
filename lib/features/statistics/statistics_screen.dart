import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/budget/budget_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/glass_box.dart';
import '../home/providers/home_data_provider.dart';
import 'providers/ai_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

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
          child: Text(
            'Yüklenemedi: $e',
            style: const TextStyle(color: AppTheme.textMuted),
          ),
        ),
        data: (tenantId) => _StatisticsBody(tenantId: tenantId),
      ),
    );
  }
}

class _StatisticsBody extends ConsumerWidget {
  const _StatisticsBody({required this.tenantId});

  final String tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider(tenantId));
    final aiAsync = ref.watch(aiFeedbackProvider(tenantId));
    final budget = ref.watch(monthlyBudgetProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "İstatistikler",
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 32),
              transactionsAsync.when(
                loading: () => GlassBox(
                  radius: 20,
                  padding: const EdgeInsets.all(24),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppTheme.neonBlue),
                  ),
                ),
                error: (e, _) => GlassBox(
                  radius: 20,
                  padding: const EdgeInsets.all(24),
                  child: const Text('Veri yok'),
                ),
                data: (transactions) =>
                    _MonthlyCard(transactions: transactions, budget: budget),
              ),
              const SizedBox(height: 16),
              _BudgetCard(budget: budget),
              const SizedBox(height: 24),
              transactionsAsync.when(
                loading: () => const SizedBox(height: 200),
                error: (e, _) => const SizedBox.shrink(),
                data: (transactions) => SizedBox(
                  height: 220,
                  child: GlassBox(
                    radius: 20,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: _WeeklyBarChart(transactions: transactions),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                "Pusula A.I Analizi",
                style: TextStyle(color: AppTheme.textMuted, fontSize: 18),
              ),
              const SizedBox(height: 16),
              aiAsync.when(
                data: (data) => GlassBox(
                  radius: 20,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Risk Seviyesi:",
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                          Text(
                            data.riskLevel == "High"
                                ? "Yüksek"
                                : data.riskLevel == "Medium"
                                ? "Orta"
                                : data.riskLevel == "Low"
                                ? "Düşük"
                                : data.riskLevel,
                            style: TextStyle(
                              color: data.riskLevel == "High"
                                  ? Colors.redAccent
                                  : data.riskLevel == "Medium"
                                  ? Colors.orange
                                  : AppTheme.neonGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        data.feedback,
                        style: const TextStyle(
                          color: AppTheme.textBright,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      if (data.categoryBreakdown.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const Text(
                          "Kategori dağılımı",
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...data.categoryBreakdown.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    c.category,
                                    style: const TextStyle(
                                      color: AppTheme.textBright,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  "\$${c.total.toStringAsFixed(0)} (%${c.percent.toStringAsFixed(0)})",
                                  style: const TextStyle(
                                    color: AppTheme.neonBlue,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (data.tips.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const Text(
                          "Öneriler",
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...data.tips.map(
                          (tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  size: 18,
                                  color: AppTheme.neonBlue,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: const TextStyle(
                                      color: AppTheme.textBright,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                loading: () => const GlassBox(
                  radius: 20,
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.neonPurple,
                    ),
                  ),
                ),
                error: (e, _) => Text(
                  'A.I hatası: $e',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  const _BudgetCard({required this.budget});

  final double? budget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (budget == null || budget! <= 0) {
      return GlassBox(
        radius: 20,
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aylık bütçe hedefi',
              style: TextStyle(color: AppTheme.textMuted),
            ),
            TextButton(
              onPressed: () => _showSetBudgetDialog(context, ref),
              child: const Text(
                'Bütçe belirle',
                style: TextStyle(color: AppTheme.neonBlue),
              ),
            ),
          ],
        ),
      );
    }
    return GlassBox(
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bütçe: \$${budget!.toStringAsFixed(0)}',
                style: const TextStyle(color: AppTheme.textMuted),
              ),
              TextButton(
                onPressed: () => _showSetBudgetDialog(context, ref),
                child: const Text(
                  'Değiştir',
                  style: TextStyle(color: AppTheme.neonBlue, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSetBudgetDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: budget?.toStringAsFixed(0));
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.backgroundDark,
        title: const Text(
          'Aylık bütçe',
          style: TextStyle(color: AppTheme.textBright),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tutar (\$)',
            border: OutlineInputBorder(),
          ),
          style: const TextStyle(color: AppTheme.textBright),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(controller.text);
              ref.read(monthlyBudgetProvider.notifier).setBudget(v);
              Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}

class _MonthlyCard extends StatelessWidget {
  const _MonthlyCard({required this.transactions, this.budget});

  final List<TransactionItem> transactions;
  final double? budget;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final thisMonth = transactions.where((t) {
      return t.createdAt.year == now.year && t.createdAt.month == now.month;
    }).toList();
    final lastMonth = transactions.where((t) {
      final lm = now.month == 1
          ? DateTime(now.year - 1, 12)
          : DateTime(now.year, now.month - 1);
      return t.createdAt.year == lm.year && t.createdAt.month == lm.month;
    }).toList();
    final thisSum = thisMonth.fold<double>(0, (s, t) => s + t.amount);
    final lastSum = lastMonth.fold<double>(0, (s, t) => s + t.amount);
    final pct = lastSum > 0 ? ((thisSum - lastSum) / lastSum * 100) : 0.0;
    final progress = budget != null && budget! > 0
        ? (thisSum / budget!).clamp(0.0, 1.0)
        : null;

    return GlassBox(
      radius: 20,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Aylık Harcama",
                style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
              ),
              Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    size: 16,
                    color: pct > 0 ? Colors.redAccent : AppTheme.neonGreen,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(0)}% geçen aya göre",
                    style: TextStyle(
                      fontSize: 12,
                      color: pct > 0 ? Colors.redAccent : AppTheme.neonGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "\$${thisSum.toStringAsFixed(2)}",
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 40,
                color: AppTheme.neonBlue,
              ),
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppTheme.glassWhite,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      progress >= 1 ? Colors.redAccent : AppTheme.neonGreen,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart({required this.transactions});

  final List<TransactionItem> transactions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    final daySums = days.map((d) {
      final sum = transactions
          .where((t) {
            return t.createdAt.year == d.year &&
                t.createdAt.month == d.month &&
                t.createdAt.day == d.day;
          })
          .fold<double>(0, (s, t) => s + t.amount);
      return sum;
    }).toList();
    final maxY = daySums.isEmpty
        ? 1.0
        : daySums.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);

    final barGroups = daySums.asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value,
            color: const Color(0xFF5C6BC0),
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ],
        showingTooltipIndicators: [0],
      );
    }).toList();

    const dayLabels = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i >= 0 && i < days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      dayLabels[days[i].weekday - 1],
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
              reservedSize: 28,
            ),
          ),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i >= 0 && i < daySums.length) {
                  final v = daySums[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: Text(
                      v == 0 ? '0' : v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0),
                      style: const TextStyle(
                        color: AppTheme.textBright,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
      duration: const Duration(milliseconds: 300),
    );
  }
}
