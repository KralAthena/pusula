import 'package:flutter_test/flutter_test.dart';
import 'package:pusula/features/auth/providers/auth_state.dart';

void main() {
  group('AuthState', () {
    test('default state is not authenticated', () {
      const state = AuthState();
      expect(state.isAuthenticated, false);
      expect(state.isLoading, false);
      expect(state.error, isNull);
    });

    test('copyWith updates isAuthenticated', () {
      const state = AuthState();
      final updated = state.copyWith(isAuthenticated: true);
      expect(updated.isAuthenticated, true);
    });

    test('copyWith updates error', () {
      const state = AuthState();
      final updated = state.copyWith(error: 'Invalid credentials');
      expect(updated.error, 'Invalid credentials');
    });
  });
}
