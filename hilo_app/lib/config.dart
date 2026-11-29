class AppConfig {
  /// Dirección del backend.
  /// Puedes sobreescribirla al compilar con --dart-define=API_URL=...
  static const String apiBaseUrl =
      String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://hilo-backend-o5bd.onrender.com',
  );
}
