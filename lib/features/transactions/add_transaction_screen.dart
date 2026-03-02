import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/socket_service.dart';
import '../home/providers/home_data_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

const _kCategories = ['Genel', 'Yemek', 'Ulaşım', 'Kira', 'Eğlence'];
const _kCategoriesApi = [
  'General',
  'Food',
  'Transport',
  'Rent',
  'Entertainment',
];

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  String _amount = "0.00";
  int _categoryIndex = 0;
  bool _isLoading = false;

  void _addKey(String key) {
    setState(() {
      if (key == '.') {
        if (_amount.contains('.')) return;
        _amount = _amount == "0.00" ? "0." : '$_amount.';
        return;
      }
      if (key == '⌫') {
        if (_amount.length > 1) {
          _amount = _amount.substring(0, _amount.length - 1);
          if (_amount.endsWith('.'))
            _amount = _amount.substring(0, _amount.length - 1);
        }
        if (_amount.isEmpty || _amount == '0') _amount = '0.00';
        return;
      }
      if (_amount == "0.00" || _amount == "0") {
        _amount = key == '0' ? "0.00" : key;
        return;
      }
      if (_amount.contains('.')) {
        final parts = _amount.split('.');
        if (parts[1].length >= 2) return;
      }
      _amount += key;
    });
  }

  Future<void> _submitTransaction() async {
    final amountValue = double.tryParse(_amount.replaceAll(',', '.'));
    if (amountValue == null || amountValue <= 0 || _isLoading) return;
    setState(() => _isLoading = true);

    final tenantId =
        ref.read(tenantIdProvider).value ??
        '00000000-0000-0000-0000-000000000000';

    try {
      final dio = ref.read(dioProvider);
      await dio.post(
        '/tenants/$tenantId/events',
        data: {
          "type": "EXPENSE",
          "payload": {
            "amount": amountValue,
            "category": _kCategoriesApi[_categoryIndex],
          },
        },
      );

      ref.read(socketProvider).socket?.emit('new_transaction', {
        "user": "Alex",
        "amount": amountValue,
        "type": "EXPENSE",
        "category": _kCategoriesApi[_categoryIndex],
      });

      ref.invalidate(balanceProvider(tenantId));
      ref.invalidate(transactionsProvider(tenantId));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harcama başarıyla kaydedildi!'),
          backgroundColor: AppTheme.neonGreen,
        ),
      );
      setState(() => _amount = '0.00');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text(
              "Harcama Ekle",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 12),
            RepaintBoundary(
              child: Text(
                "\$$_amount",
                style: const TextStyle(
                  fontSize: 48,
                  color: AppTheme.textBright,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_kCategories.length, (i) {
                  final selected = i == _categoryIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(_kCategories[i]),
                      selected: selected,
                      onSelected: (_) => setState(() => _categoryIndex = i),
                      selectedColor: const Color(0xFF37474F),
                      checkmarkColor: AppTheme.textBright,
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A30),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white24, width: 1.5),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: RepaintBoundary(
                  child: Column(
                    children: [
                      Expanded(
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 1.15,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                              ),
                          itemCount: 12,
                          itemBuilder: (context, index) {
                            String label;
                            if (index < 9) {
                              label = '${index + 1}';
                            } else if (index == 9) {
                              label = '.';
                            } else if (index == 10) {
                              label = '0';
                            } else {
                              return Material(
                                color: const Color(0xFF363640),
                                borderRadius: BorderRadius.circular(16),
                                child: IconButton(
                                  onPressed: () => _addKey('⌫'),
                                  icon: const Icon(
                                    Icons.backspace_outlined,
                                    color: AppTheme.textBright,
                                    size: 28,
                                  ),
                                ),
                              );
                            }
                            return Material(
                              color: const Color(0xFF404050),
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                onTap: () => _addKey(label),
                                borderRadius: BorderRadius.circular(16),
                                child: Center(
                                  child: Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 34,
                                      color: Color(0xFFFFFFFF),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF37474F),
                            foregroundColor: AppTheme.textBright,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _submitTransaction,
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: AppTheme.backgroundDark,
                                )
                              : const Text(
                                  "Kaydet",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textBright,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
