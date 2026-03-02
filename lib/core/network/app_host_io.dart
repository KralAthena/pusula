// Mobile (Android/iOS): dart:io ile Platform kullanılır. Android emulator = 10.0.2.2

import 'dart:io';

String get apiBaseUrl {
  const env = String.fromEnvironment('API_URL', defaultValue: '');
  if (env.isNotEmpty) return env;
  return Platform.isAndroid
      ? 'http://10.0.2.2:8080/v1'
      : 'http://127.0.0.1:8080/v1';
}

String get socketBaseUrl {
  const env = String.fromEnvironment('SOCKET_URL', defaultValue: '');
  if (env.isNotEmpty) return env;
  return Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://127.0.0.1:3000';
}

String get aiBaseUrl {
  const env = String.fromEnvironment('AI_URL', defaultValue: '');
  if (env.isNotEmpty) return env;
  return Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
}
