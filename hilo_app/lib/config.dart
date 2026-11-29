class AppConfig {
  /// Dirección del backend.
  /// - Emulador de Android: 10.0.2.2 apunta a tu computadora (ya viene así).
  /// - Celular real: usa la IP de tu PC, por ejemplo:
  ///   flutter run --dart-define=API_URL=http://192.168.1.10:3000
  /// - Ya publicado (Render, etc.): pon aquí la URL https del backend.
static const String apiBaseUrl =
    String.fromEnvironment('API_URL', defaultValue: 'https://hilo-backend-o5bd.onrender.com');
}
