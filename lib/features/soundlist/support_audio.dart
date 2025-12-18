import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../utils/constant.dart';
import '../../utils/sharedprefs.dart';
import 'models/support_audio_model.dart';

class SupportAudioRepository {
  Future<List<SupportAudioModel>> fetchItems(int page, int pageSize) async {
    if (page > 1) return [];
    final url = Uri.parse('$baseUrl/audio/support');

    try {
      final response = await http.get(
        url,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load items: ${response.statusCode} ${response.reasonPhrase}',
        );
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      log(body.toString());
      return (body as List).map((p) => SupportAudioModel.fromJson(p)).toList();
    } catch (e) {
      log('Error fetching items: $e');
      throw Exception('Error fetching items: $e');
    }
  }
}

final supportAudioRepositoryProvider = Provider(
  (ref) => SupportAudioRepository(),
);
