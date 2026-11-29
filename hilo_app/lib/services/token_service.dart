import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'database_service.dart';

/// Llave de acceso del dispositivo (reemplaza al usuario y contraseña).
///
/// Nota: desde Android 6/10 el sistema ya no deja leer la MAC ni el número de serie,
/// así que la llave se arma con los datos del equipo + un valor aleatorio + la fecha
/// de registro, y se guarda en SQLite.
class TokenService {
  static const tokenKey = 'device_token';
  static const registeredKey = 'registered_at';

  static Future<String> getOrCreate(DatabaseService db) async {
    final existing = await db.getSetting(tokenKey);
    if (existing != null && existing.isNotEmpty) return existing;

    var info = 'dispositivo-desconocido';
    try {
      final a = await DeviceInfoPlugin().androidInfo;
      info = '${a.brand}|${a.model}|${a.id}';
    } catch (_) {}

    final rnd = Random.secure();
    final salt = base64Url.encode(List<int>.generate(16, (_) => rnd.nextInt(256)));
    final fecha = DateTime.now().toIso8601String();
    final token = sha256.convert(utf8.encode('$info|$salt|$fecha')).toString();

    await db.setSetting(tokenKey, token);
    await db.setSetting(registeredKey, fecha);
    return token;
  }
}
