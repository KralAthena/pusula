import 'package:flutter_test/flutter_test.dart';
import 'package:pusula/core/env/app_env.dart';

void main() {
  test('isDevEnv is a bool', () {
    expect(isDevEnv, isA<bool>());
  });
}
