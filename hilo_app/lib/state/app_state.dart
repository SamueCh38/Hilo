import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../models/profile.dart';
import '../models/tutorial.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../services/database_service.dart';
import '../services/token_service.dart';

/// Estado general de la app: perfil, chat, tutoriales, conexión y ajustes.
class AppState extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final ConnectivityService _connectivity = ConnectivityService();
  ApiService _api = ApiService('');
  StreamSubscription<bool>? _sub;

  bool ready = false;
  bool isOnline = true;
  bool busy = false;
  bool isDark = false;
  double fontScale = 1.0;
  bool askBeforeSave = true;
  String token = '';
  Profile? profile;
  List<Tutorial> tutorials = [];
  final List<ChatMessage> messages = [];

  // ---------------------------------------------------------------- inicio
  Future<void> init() async {
    await _loadFromDb();
    isOnline = await _connectivity.isOnline();
    _sub = _connectivity.onChange.listen((online) {
      isOnline = online;
      notifyListeners();
    });
    ready = true;
    notifyListeners();
  }

  Future<void> _loadFromDb() async {
    token = await TokenService.getOrCreate(_db);
    _api = ApiService(token);
    isDark = (await _db.getSetting('dark')) == '1';
    fontScale = double.tryParse(await _db.getSetting('font_scale') ?? '') ?? 1.0;
    askBeforeSave = (await _db.getSetting('ask_before_save')) != '0';
    final p = await _db.getSetting('profile');
    profile = p == null ? null : Profile.fromJson(p);
    tutorials = await _db.getTutorials();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------- ajustes
  Future<void> setDark(bool value) async {
    isDark = value;
    notifyListeners();
    await _db.setSetting('dark', value ? '1' : '0');
  }

  Future<void> setFontScale(double value) async {
    fontScale = value;
    notifyListeners();
    await _db.setSetting('font_scale', value.toStringAsFixed(2));
  }

  Future<void> setAskBeforeSave(bool value) async {
    askBeforeSave = value;
    notifyListeners();
    await _db.setSetting('ask_before_save', value ? '1' : '0');
  }

  // ---------------------------------------------------------------- perfil
  Future<void> saveProfile(Profile p) async {
    profile = p;
    notifyListeners();
    await _db.setSetting('profile', p.toJson());
  }

  Future<void> updateProfileWithAi(String text) async {
    await _requireOnline('Para cambiar tu información hablando necesito internet. Puedes tocar cada bloque para editarla a mano.');
    final updated = await _api.updateProfile(text: text, profile: profile ?? const Profile());
    await saveProfile(updated);
  }

  // ---------------------------------------------------------------- chat
  void startNewChat() {
    messages.clear();
    notifyListeners();
  }

  List<Map<String, String>> _history() {
    final recent = messages.length > 8 ? messages.sublist(messages.length - 8) : messages;
    return recent
        .map((m) => {'role': m.sender == Sender.user ? 'user' : 'assistant', 'text': m.text})
        .toList();
  }

  Future<void> sendMessage(String text) async {
    final t = text.trim();
    if (t.isEmpty || busy) return;

    final history = _history();
    messages.add(ChatMessage(sender: Sender.user, text: t));
    busy = true;
    notifyListeners();

    try {
      isOnline = await _connectivity.isOnline();
      if (!isOnline) {
        _offlineAnswer(t);
      } else {
        try {
          final r = await _api.chat(
            message: t,
            profile: profile ?? const Profile(),
            history: history,
          );
          final msg = ChatMessage(
            sender: Sender.hilo,
            text: r.reply,
            canSave: true,
            suggestedTitle: r.title ?? _titleFrom(t),
          );
          messages.add(msg);
          if (!askBeforeSave) await saveTutorialFrom(msg);
        } on ApiException catch (e) {
          messages.add(ChatMessage(
            sender: Sender.hilo,
            text: 'Ahora no pude consultar a Hilo en la nube. ${e.message}\n\nMientras tanto, puedes revisar tus Tutoriales guardados.',
          ));
        }
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Sin internet: busca en los tutoriales guardados (SQLite) algo parecido.
  void _offlineAnswer(String question) {
    final words = _norm(question).split(RegExp(r'\s+')).where((w) => w.length > 3).toSet();
    Tutorial? best;
    var bestScore = 0;
    for (final t in tutorials) {
      final haystack = _norm('${t.title} ${t.content}');
      final score = words.where(haystack.contains).length;
      if (score > bestScore) {
        bestScore = score;
        best = t;
      }
    }
    if (best != null) {
      messages.add(ChatMessage(
        sender: Sender.hilo,
        text: 'Ahorita no tengo internet, pero encontré esta guía que guardaste:\n\n**${best.title}**\n${best.content}',
      ));
    } else {
      messages.add(ChatMessage(
        sender: Sender.hilo,
        text: 'Ahorita no tengo internet y no encontré nada parecido en tus Tutoriales guardados. Cuando vuelva la señal, con gusto te ayudo con esto. También puedes abrir tus Tutoriales desde el menú.',
      ));
    }
  }

  String _norm(String s) => s
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ñ', 'n')
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');

  String _titleFrom(String q) {
    final s = q.trim();
    if (s.isEmpty) return 'Tutorial';
    final cut = s.length > 60 ? '${s.substring(0, 60)}…' : s;
    return cut[0].toUpperCase() + cut.substring(1);
  }

  // ---------------------------------------------------------------- tutoriales
  Future<void> saveTutorialFrom(ChatMessage m) async {
    await _db.insertTutorial(Tutorial(title: m.suggestedTitle ?? 'Tutorial', content: m.text));
    tutorials = await _db.getTutorials();
    m.saved = true;
    notifyListeners();
  }

  void dismissSave(ChatMessage m) {
    m.dismissed = true;
    notifyListeners();
  }

  Future<Tutorial> createTutorial(String topic) async {
    await _requireOnline('Para crear un tutorial nuevo necesito internet.');
    final r = await _api.tutorial(topic: topic, profile: profile ?? const Profile());
    final t = Tutorial(title: r.title, content: r.content);
    await _db.insertTutorial(t);
    tutorials = await _db.getTutorials();
    notifyListeners();
    return t;
  }

  Future<void> deleteTutorial(Tutorial t) async {
    if (t.id == null) return;
    await _db.deleteTutorial(t.id!);
    tutorials = await _db.getTutorials();
    notifyListeners();
  }

  // ---------------------------------------------------------------- migración por QR
  Future<String> createTransferCode() async {
    await _requireOnline('Para pasar tus datos a otro teléfono necesito internet.');
    return _api.createTransfer(await _db.exportAll());
  }

  /// Teléfono nuevo: descarga los datos con el código del QR y reemplaza los locales.
  Future<void> importFromCode(String code) async {
    await _requireOnline('Para recibir tus datos necesito internet.');
    final clean = code.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (clean.isEmpty) throw ApiException('Escribe o escanea el código.');
    final data = await _api.fetchTransfer(clean);
    await _db.importAll(data);
    messages.clear();
    await _loadFromDb();
    notifyListeners();
  }

  Future<void> _requireOnline(String message) async {
    isOnline = await _connectivity.isOnline();
    if (!isOnline) {
      notifyListeners();
      throw ApiException(message);
    }
  }
}
