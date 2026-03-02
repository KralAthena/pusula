import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final monthlyBudgetProvider = NotifierProvider<MonthlyBudgetNotifier, double?>(
  MonthlyBudgetNotifier.new,
);

class MonthlyBudgetNotifier extends Notifier<double?> {
  static const _key = 'monthly_budget';

  @override
  double? build() {
    Future.microtask(() => _load());
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getDouble(_key);
    if (value != null) state = value;
  }

  Future<void> setBudget(double? amount) async {
    state = amount;
    final prefs = await SharedPreferences.getInstance();
    if (amount == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setDouble(_key, amount);
    }
  }
}
