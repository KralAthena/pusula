/// Application environment: dev or prod.
/// Set via --dart-define=APP_ENV=dev or APP_ENV=prod (default: prod).
bool get isDevEnv {
  const env = String.fromEnvironment('APP_ENV', defaultValue: 'prod');
  return env == 'dev';
}
