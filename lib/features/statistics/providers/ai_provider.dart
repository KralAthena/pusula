import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/app_host.dart';
import '../../home/providers/home_data_provider.dart';

final aiServiceProvider = Provider<AiService>((ref) {
  final dio = ref.watch(dioProvider);
  return AiService(dio);
});

/// Fetches transactions for tenantId, then sends them to AI for analysis.
final aiFeedbackProvider = FutureProvider.family<AiFeedback, String>((
  ref,
  tenantId,
) async {
  final service = ref.watch(aiServiceProvider);
  final transactions = await ref.watch(transactionsProvider(tenantId).future);
  final expenses = transactions
      .map((t) => <String, dynamic>{'category': t.category, 'amount': t.amount})
      .toList();
  return service.getFeedback(tenantId, expenses);
});

class AiCategoryBreakdown {
  final String category;
  final double total;
  final double percent;

  AiCategoryBreakdown({
    required this.category,
    required this.total,
    required this.percent,
  });

  factory AiCategoryBreakdown.fromJson(Map<String, dynamic> json) {
    return AiCategoryBreakdown(
      category: json['category'] as String? ?? 'General',
      total: (json['total'] as num?)?.toDouble() ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class AiFeedback {
  final String feedback;
  final String riskLevel;
  final List<AiCategoryBreakdown> categoryBreakdown;
  final List<String> tips;

  AiFeedback({
    required this.feedback,
    required this.riskLevel,
    this.categoryBreakdown = const [],
    this.tips = const [],
  });

  factory AiFeedback.fromJson(Map<String, dynamic> json) {
    final breakdownList = json['category_breakdown'] as List<dynamic>? ?? [];
    final tipsList = json['tips'] as List<dynamic>? ?? [];
    return AiFeedback(
      feedback: json['feedback'] as String? ?? '',
      riskLevel: json['risk_level'] as String? ?? 'Bilinmiyor',
      categoryBreakdown: breakdownList
          .map((e) => AiCategoryBreakdown.fromJson(e as Map<String, dynamic>))
          .toList(),
      tips: tipsList.map((e) => e as String).toList(),
    );
  }
}

class AiService {
  final Dio _dio;

  AiService(this._dio);

  Future<AiFeedback> getFeedback(
    String userId,
    List<Map<String, dynamic>> expenses,
  ) async {
    try {
      final response = await _dio.post(
        '$aiBaseUrl/analyze_spending',
        data: {'user_id': userId, 'expenses': expenses},
      );

      return AiFeedback.fromJson(response.data);
    } catch (e) {
      // Fallback in case python service is offline
      return AiFeedback(
        feedback:
            "AI Servisi şu an ulaşılamıyor. Lütfen daha sonra tekrar deneyin.",
        riskLevel: "Bilinmiyor",
        tips: const [
          "Backend çalışınca kategori özeti ve öneriler burada görünecek.",
        ],
      );
    }
  }
}
