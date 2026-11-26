import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hilo_local.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabla de perfil y token ligado al dispositivo
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY,
            device_token TEXT,
            who_am_i TEXT,
            preferences TEXT,
            important_info TEXT,
            font_scale REAL
          )
        ''');

        // Tabla de tutoriales guardados para consulta Offline
        await db.execute('''
          CREATE TABLE tutorials (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            content TEXT,
            created_at TEXT
          )
        ''');

        // Tabla de citas locales autorizadas (Pantalla 5)
        await db.execute('''
          CREATE TABLE appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            description TEXT
          )
        ''');

        // Token único ligado a dispositivo y fecha de registro
        final token = 'HILO-${DateTime.now().millisecondsSinceEpoch}';

        // Datos iniciales exactos de la Pantalla 8
        await db.insert('user_profile', {
          'id': 1,
          'device_token': token,
          'who_am_i':
              'Tu nombre es Juan, tienes 68 años, vives en CDMX y eres pensionado del programa INAPAM.',
          'preferences':
              'Quieres que te hable de manera sencilla y directa, te busque soluciones fáciles de cumplir por tu cuenta y cerca de tu domicilio.',
          'important_info':
              'Tienes una cuenta en Banco Bienestar donde recibes tu pensión, tienes problemas para caminar distancias largas y sueles tomarte la presión cada tercer día.',
          'font_scale': 1.0,
        });

        // Cita médica registrada (Pantalla 5)
        await db.insert('appointments', {
          'description':
              'Cita médica de rutina esta semana a las 9:00 a. m. en la Clínica de Medicina Familiar 50 del IMSS.',
        });

        // Los 4 tutoriales iniciales exactos de la Pantalla 7
        final initialTutorials = [
          {
            'title': '¿Cómo retirar dinero con mi tarjeta Bienestar?',
            'content':
                '• Opción sin comisión: En cualquier sucursal o cajero automático del Banco del Bienestar.\n'
                '• Otras alternativas: En cajeros de otros bancos o cajas de supermercados participantes (cobran comisión).\n'
                '• Tip rápido: Lleva tu tarjeta física y ten a la mano tu NIP.',
            'created_at': DateTime.now().toIso8601String(),
          },
          {
            'title': '¿Dónde puedo sacar mis citas en el IMSS?',
            'content':
                '1. En la app móvil IMSS Digital con tu CURP y correo electrónico.\n'
                '2. Llamando al 800 681 2525 de lunes a viernes.\n'
                '3. Directamente en la unifila o módulo de atención de tu Clínica de Medicina Familiar (CMF 50).',
            'created_at': DateTime.now().toIso8601String(),
          },
          {
            'title': '¿Cómo pedir por Mercado Libre?',
            'content':
                '1. Busca el producto que necesitas y revisa que tenga buena calificación.\n'
                '2. Presiona "Comprar ahora" y confirma tu domicilio en CDMX.\n'
                '3. Elige pagar con tarjeta o en efectivo en tienda OXXO y guarda tu comprobante.',
            'created_at': DateTime.now().toIso8601String(),
          },
          {
            'title': '¿Dónde puedo pagar mi recibo de la luz?',
            'content':
                '• En cajeros automáticos CFEmáticos (abiertos las 24 horas).\n'
                '• En tiendas de conveniencia (OXXO, 7-Eleven) o supermercados llevando tu recibo impreso.\n'
                '• Desde la app CFE Contigo sin salir de casa.',
            'created_at': DateTime.now().toIso8601String(),
          },
        ];

        for (final tut in initialTutorials) {
          await db.insert('tutorials', tut);
        }
      },
    );
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final db = await database;
    final res = await db.query('user_profile', where: 'id = 1');
    return res.first;
  }

  static Future<void> updateProfileField(String field, String value) async {
    final db = await database;
    await db.update('user_profile', {field: value}, where: 'id = 1');
  }

  static Future<List<Map<String, dynamic>>> getTutorials() async {
    final db = await database;
    return await db.query('tutorials', orderBy: 'id ASC');
  }

  static Future<void> saveTutorial(String title, String content) async {
    final db = await database;
    await db.insert('tutorials', {
      'title': title,
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<String> getAppointmentsSummary() async {
    final db = await database;
    final res = await db.query('appointments');
    return res.map((e) => e['description'].toString()).join('\n');
  }
}