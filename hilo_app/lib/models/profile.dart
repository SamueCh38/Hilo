import 'dart:convert';

class Profile {
  final String nombre;
  final int? edad;
  final String escolaridad;
  final String ubicacion;
  final String trato; // "tú" o "usted"
  final String datosExtra; // ej. "eres pensionado del programa INAPAM"
  final String preferencias;
  final String importante;

  const Profile({
    this.nombre = '',
    this.edad,
    this.escolaridad = '',
    this.ubicacion = '',
    this.trato = 'tú',
    this.datosExtra = '',
    this.preferencias = '',
    this.importante = '',
  });

  Profile copyWith({
    String? nombre,
    int? edad,
    String? escolaridad,
    String? ubicacion,
    String? trato,
    String? datosExtra,
    String? preferencias,
    String? importante,
  }) {
    return Profile(
      nombre: nombre ?? this.nombre,
      edad: edad ?? this.edad,
      escolaridad: escolaridad ?? this.escolaridad,
      ubicacion: ubicacion ?? this.ubicacion,
      trato: trato ?? this.trato,
      datosExtra: datosExtra ?? this.datosExtra,
      preferencias: preferencias ?? this.preferencias,
      importante: importante ?? this.importante,
    );
  }

  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'edad': edad,
        'escolaridad': escolaridad,
        'ubicacion': ubicacion,
        'trato': trato,
        'datosExtra': datosExtra,
        'preferencias': preferencias,
        'importante': importante,
      };

  factory Profile.fromMap(Map<String, dynamic> m) {
    final edadRaw = m['edad'];
    return Profile(
      nombre: (m['nombre'] ?? '').toString(),
      edad: edadRaw is num ? edadRaw.toInt() : int.tryParse('${edadRaw ?? ''}'),
      escolaridad: (m['escolaridad'] ?? '').toString(),
      ubicacion: (m['ubicacion'] ?? '').toString(),
      trato: (m['trato'] ?? 'tú').toString(),
      datosExtra: (m['datosExtra'] ?? '').toString(),
      preferencias: (m['preferencias'] ?? '').toString(),
      importante: (m['importante'] ?? '').toString(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Profile.fromJson(String s) =>
      Profile.fromMap(jsonDecode(s) as Map<String, dynamic>);

  // Textos para la pantalla de Opciones (pantalla 8 del diseño)
  String get quienSoy {
    final partes = <String>[];
    if (nombre.isNotEmpty) partes.add('Tu nombre es $nombre');
    if (edad != null) partes.add('tienes $edad años');
    if (ubicacion.isNotEmpty) partes.add('vives en $ubicacion');
    var texto = partes.isEmpty ? 'Aún no me has contado quién eres' : partes.join(', ');
    if (datosExtra.isNotEmpty) texto += ' y $datosExtra';
    return '$texto.';
  }

  String get preferenciasTexto => preferencias.isNotEmpty
      ? preferencias
      : 'Quieres que te hable de forma sencilla y directa.';

  String get importanteTexto => importante.isNotEmpty
      ? importante
      : 'Aún no me has contado nada importante. Dime lo que quieras que recuerde.';
}
