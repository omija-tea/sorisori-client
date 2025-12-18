import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../utils/constant.dart';
import '../../utils/sharedprefs.dart';
import '../soundlist/models/support_audio_model.dart';

class SupportAudioRepository {
  Future<SupportAudioModel> fetchSupportAudio(int supportAudioId) async {
    final url = Uri.parse('$baseUrl/audio/support/detail/$supportAudioId');

    try {
      final response = await http.get(
        url,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load support audio: ${response.statusCode}');
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      log(body.toString());
      return SupportAudioModel.fromJson(body);
    } catch (e) {
      log('Error fetching support audio: $e');
      throw Exception('Error fetching support audio: $e');
    }
  }

  /// Download support audio file from server
  /// Returns the local file path where the audio was saved
  Future<String> downloadSupportAudioFile(int supportAudioId) async {
    final url = Uri.parse('$baseUrl/audio/support/file/$supportAudioId');

    try {
      final response = await http.get(
        url,
        headers: {
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to download support audio file: ${response.statusCode}',
        );
      }

      // Get the temporary directory to save the file
      final directory = await getTemporaryDirectory();

      // Extract file extension from content-type or default to m4a
      String extension = 'm4a';
      final contentType = response.headers['content-type'];
      if (contentType != null) {
        if (contentType.contains('wav')) {
          extension = 'wav';
        } else if (contentType.contains('m4a') || contentType.contains('mp4')) {
          extension = 'm4a';
        }
      }

      // Create file path
      final filePath =
          '${directory.path}/support_audio_$supportAudioId.$extension';
      final file = File(filePath);

      // Write the file
      await file.writeAsBytes(response.bodyBytes);

      log('Support audio file downloaded to: $filePath');
      return filePath;
    } catch (e) {
      log('Error downloading support audio file: $e');
      throw Exception('Error downloading support audio file: $e');
    }
  }

  /// Upload a support audio file with annotations
  Future<String> uploadSupportAudio(
    String filePath,
    String filename,
    String labelsJson,
  ) async {
    final url = Uri.parse('$baseUrl/audio/support');

    try {
      final request = http.MultipartRequest('POST', url);

      // Headers
      request.headers.addAll({
        'user-key': SharedPrefs.getString('auth_key')!,
      });

      // Attach file
      final file = await http.MultipartFile.fromPath('file', filePath);
      request.files.add(file);

      // Add form fields
      request.fields['filename'] = filename;
      request.fields['labels_json'] = labelsJson;

      final streamed = await request.send();
      final resp = await http.Response.fromStream(streamed);

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final body = resp.body.isNotEmpty ? jsonDecode(resp.body) : null;
        return body != null && body['message'] != null
            ? body['message'] as String
            : 'Upload success';
      } else {
        log('Upload failed: ${resp.statusCode} ${resp.body}');
        throw Exception('Upload failed: ${resp.statusCode}');
      }
    } catch (e) {
      log('Error uploading support audio: $e');
      throw Exception('Error uploading support audio: $e');
    }
  }
}

final supportAudioRepositoryProvider = Provider(
  (ref) => SupportAudioRepository(),
);
