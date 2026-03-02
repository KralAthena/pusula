import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pusula/features/auth/providers/auth_provider.dart';

void main() {
  group('AuthNotifier', () {
    test('initial state is not authenticated', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.isLoading, false);
      expect(state.error, isNull);
    });
  });
}
