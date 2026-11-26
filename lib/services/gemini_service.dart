import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'database_service.dart';

class HiloChatReply {
  final String text;
  final String offerSavePrompt;
  final String suggestedTitle;
  final bool isOffline;

  HiloChatReply({
    required this.text,
    required this.offerSavePrompt,
    required this.suggestedTitle,
    required this.isOffline,
  });
}

class GeminiService {
  // Cambia esto a tu backend local/nube (ej. 'http://10.0.2.2:3000/api/chat' en emulador Android)
  static const String backendUrl = 'http://10.0.2.2:3000/api/chat';

  static Future<bool> hasConnection() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  static Future<HiloChatReply> askHilo(String prompt) async {
    final profile = await DatabaseService.getProfile();
    final appointments = await DatabaseService.getAppointmentsSummary();
    final online = await hasConnection();

    if (online) {
      try {
        final response = await http
            .post(
              Uri.parse(backendUrl),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'message': prompt,
                'profile': {
                  'who_am_i': profile['who_am_i'],
                  'preferences': profile['preferences'],
                  'important_info': profile['important_info'],
                },
                'appointments': appointments,
              }),
            )
            .timeout(const Duration(seconds: 12));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return HiloChatReply(
            text: data['reply'] ?? '',
            offerSavePrompt: data['savePrompt'] ??
                '¿Te gustaría guardar estos pasos en Tutoriales para tenerlos listos sin gastar datos?',
            suggestedTitle: data['suggestedTitle'] ?? prompt,
            isOffline: false,
          );
        }
      } catch (_) {
        // Si el backend aún no está encendido o falla la red, pasa a respuesta guiada local
      }
    }

    // Respuestas de respaldo / modo Offline para las consultas clave de la demo
    return _localFallbackReply(prompt, appointments);
  }

  static HiloChatReply _localFallbackReply(
    String prompt,
    String appointments,
  ) {
    final q = prompt.toLowerCase();

    if (q.contains('licencia')) {
      return HiloChatReply(
        text: '¡Qué emoción dar ese paso! En la CDMX lo tienes muy a la mano y es súper sencillo seguir el hilo:\n'
            '  1. Reúne tus básicos: Identificación oficial vigente, comprobante de domicilio de la CDMX (no mayor a 3 meses) y tu línea de captura pagada.\n'
            '  2. Agenda tu cita: Entra al portal de la Secretaría de Movilidad (SEMOVI) con tu Llave CDMX y aparta día y hora en el módulo que más te convenga.\n'
            '  3. Acude con tus papeles: Lleva todo impreso y en original a tu cita (si es primera vez, considera la evaluación/requisitos vigentes del tipo de licencia que necesites).',
        offerSavePrompt:
            '¿Quieres que guardemos esto como un tutorial para tenerlo a la mano cuando lo ocupes?',
        suggestedTitle: '¿Cómo tramitar mi licencia en CDMX?',
        isOffline: true,
      );
    }

    if (q.contains('bienestar') || q.contains('sacar dinero') || q.contains('retirar')) {
      return HiloChatReply(
        text: '¡Sin comisiones y bien cerquita de ti en la CDMX!\n'
            '• La opción más directa: En cualquier sucursal o cajero automático del Banco del Bienestar, donde retiras sin cobro adicional por comisión.\n'
            '• Otras alternativas: En cajeros de otros bancos o en cajas de supermercados/tiendas participantes, aunque ahí sí suelen cobrar una comisión extra por retiro o consulta.\n'
            '• Tip rápido: Lleva tu tarjeta física y ten a la mano tu NIP; si hay mucha fila en un cajero, revisa si hay otra sucursal cercana en tu alcaldía.',
        offerSavePrompt:
            '¿Te gustaría guardar estos pasos en Tutoriales para tenerlos listos sin gastar datos?',
        suggestedTitle: '¿Cómo retirar dinero con mi tarjeta Bienestar?',
        isOffline: true,
      );
    }

    if (q.contains('cita') || q.contains('imss')) {
      return HiloChatReply(
        text: '¡Sí, claro que sí! Tienes registrada una $appointments\n'
            'Para que llegues con toda calma y sin contratiempos, esta es la lista de documentos que pide el IMSS (obtenida desde su portal oficial):\n'
            '• Identificación oficial vigente (INE, pasaporte o cédula profesional).\n'
            '• Cartilla Nacional de Salud o documento con tu Número de Seguridad Social (NSS).\n'
            '• CURP (en copia o impresa, por si te la solicitan).\n'
            '• Comprobante de cita (digital en tu teléfono o impreso, si lo generaste en línea).',
        offerSavePrompt:
            '¿Quieres que guardemos este recordatorio y la lista en Tutoriales para revisarlos sin conexión antes de salir?',
        suggestedTitle: '¿Dónde puedo sacar mis citas en el IMSS?',
        isOffline: true,
      );
    }

    return HiloChatReply(
      text: '¡Claro que sí! Aquí tienes los pasos sencillos para "$prompt":\n'
          '• Paso 1: Revisa los requisitos básicos y ten a la mano tu identificación y datos principales.\n'
          '• Paso 2: Acude al punto de atención o portal oficial más cercano a tu domicilio.\n'
          '• Paso 3: Guarda esta guía en Tutoriales para consultarla sin conexión cuando lo necesites.',
      offerSavePrompt:
          '¿Te gustaría guardar estos pasos en Tutoriales para tenerlos listos sin gastar datos?',
      suggestedTitle: prompt,
      isOffline: true,
    );
  }
}