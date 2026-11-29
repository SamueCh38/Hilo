import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/profile.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ChatReply {
  final String reply;
  final String? title;
  ChatReply(this.reply, this.title);
}

class ApiService {
  ApiService(this.token);
  final String token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        'x-device-token': token,
      };

  Uri _uri(String path) => Uri.parse('${AppConfig.apiBaseUrl}$path');

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(const Duration(seconds: 45));
      final body = utf8.decode(res.bodyBytes);
      final decoded = body.isEmpty ? <String, dynamic>{} : jsonDecode(body);
      final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw ApiException((map['error'] ?? 'Error del servidor (${res.statusCode}).').toString());
      }
      return map;
    } on SocketException {
      throw ApiException('No pude conectarme con el servidor de Hilo.');
    } on TimeoutException {
      throw ApiException('El servidor tardó demasiado en responder.');
    } on http.ClientException {
      throw ApiException('No pude conectarme con el servidor de Hilo.');
    } on FormatException {
      throw ApiException('El servidor respondió algo que no entendí.');
    }
  }

  Future<ChatReply> chat({
    required String message,
    required Profile profile,
    required List<Map<String, String>> history,
  }) async {
    final map = await _send(() => http.post(
          _uri('/api/chat'),
          headers: _headers,
          body: jsonEncode({'message': message, 'profile': profile.toMap(), 'history': history}),
        ));
    final title = (map['title'] ?? '').toString().trim();
    return ChatReply((map['reply'] ?? '').toString(), title.isEmpty ? null : title);
  }

  Future<({String title, String content})> tutorial({
    required String topic,
    required Profile profile,
  }) async {
    final map = await _send(() => http.post(
          _uri('/api/tutorial'),
          headers: _headers,
          body: jsonEncode({'topic': topic, 'profile': profile.toMap()}),
        ));
    return (title: (map['title'] ?? topic).toString(), content: (map['content'] ?? '').toString());
  }

  Future<Profile> updateProfile({required String text, required Profile profile}) async {
    final map = await _send(() => http.post(
          _uri('/api/profile'),
          headers: _headers,
          body: jsonEncode({'text': text, 'profile': profile.toMap()}),
        ));
    return Profile.fromMap(Map<String, dynamic>.from(map['profile'] as Map));
  }

  Future<String> createTransfer(Map<String, dynamic> data) async {
    final map = await _send(() => http.post(
          _uri('/api/transfer'),
          headers: _headers,
          body: jsonEncode({'data': data}),
        ));
    return (map['code'] ?? '').toString();
  }

  Future<Map<String, dynamic>> fetchTransfer(String code) async {
    final map = await _send(() => http.get(_uri('/api/transfer/$code'), headers: _headers));
    return Map<String, dynamic>.from(map['data'] as Map);
  }

  Future<void> backup(Map<String, dynamic> data) async {
    await _send(() => http.put(
          _uri('/api/backup'),
          headers: _headers,
          body: jsonEncode({'data': data}),
        ));
  }
}
