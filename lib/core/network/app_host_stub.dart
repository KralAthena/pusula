// Web: dart:io yok, bu dosya kullanılır. localhost = 127.0.0.1

String get apiBaseUrl => const String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1:8080/v1',
);

String get socketBaseUrl => const String.fromEnvironment(
  'SOCKET_URL',
  defaultValue: 'http://127.0.0.1:3000',
);

String get aiBaseUrl => const String.fromEnvironment(
  'AI_URL',
  defaultValue: 'http://127.0.0.1:8000',
);
