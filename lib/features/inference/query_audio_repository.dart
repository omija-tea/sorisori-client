// filepath: lib/features/inference/inference_repository.dart
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../utils/constant.dart';
import '../../utils/sharedprefs.dart';
import 'models/query_audio_model.dart';

class QueryAudioRepository {
  Future<List<QueryAudioModel>> fetchItems({
    required int page,
    required int pageSize,
    required int support_audio_id,
  }) async {
    if (page > 1) return [];
    final url = Uri.parse(
      '$baseUrl/audio/query/$support_audio_id',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load query items: ${response.statusCode}');
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      log(body.toString());
      return (body as List).map((p) => QueryAudioModel.fromJson(p)).toList();
    } catch (e) {
      log('Error fetching query items: $e');
      throw Exception('Error fetching query items: $e');
    }
  }

  /// Upload a query audio file. We POST multipart to /audio/query/{support_audio_id}.
  ///
  /// Assumptions:
  /// - server accepts a multipart field named 'file' for the audio file
  /// - server accepts a form field 'filename' for the filename
  /// - support_audio_id is passed in the URL path
  Future<String> uploadQueryAudio(
    int supportAudioId,
    String filePath,
    String filename,
  ) async {
    final url = Uri.parse('$baseUrl/audio/query/$supportAudioId');

    try {
      final request = http.MultipartRequest('POST', url);

      // Headers
      request.headers.addAll({
        'user-key': SharedPrefs.getString('auth_key')!,
      });

      // Add filename as form field
      request.fields['filename'] = filename;

      // Attach file
      final file = await http.MultipartFile.fromPath('file', filePath);
      request.files.add(file);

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
      log('Error uploading query audio: $e');
      throw Exception('Error uploading query audio: $e');
    }
  }

  Future<void> startInference(int queryAudioId) async {
    final url = Uri.parse('$baseUrl/ml/inference?query_audio_id=$queryAudioId');
    try {
      final response = await http.post(
        url,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to start inference: ${response.statusCode}',
        );
      }
    } catch (e) {
      log('Error starting inference: $e');
      throw Exception('Error starting inference: $e');
    }
  }

  Future<QueryAudioModel> fetchQueryAudio(int queryAudioId) async {
    final url = Uri.parse('$baseUrl/audio/query/detail/$queryAudioId');

    try {
      final response = await http.get(
        url,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load query audio: ${response.statusCode}');
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      log(body.toString());
      return QueryAudioModel.fromJson(body);
    } catch (e) {
      log('Error fetching query audio: $e');
      throw Exception('Error fetching query audio: $e');
    }
  }

  /// Download query audio file from server
  /// Returns the local file path where the audio was saved
  Future<String> downloadQueryAudioFile(int queryAudioId) async {
    final url = Uri.parse('$baseUrl/audio/query/file/$queryAudioId');

    try {
      final response = await http.get(
        url,
        headers: {
          'user-key': SharedPrefs.getString('auth_key')!,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to download audio file: ${response.statusCode}',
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
      final filePath = '${directory.path}/query_audio_$queryAudioId.$extension';
      final file = File(filePath);

      // Write the file
      await file.writeAsBytes(response.bodyBytes);

      log('Audio file downloaded to: $filePath');
      return filePath;
    } catch (e) {
      log('Error downloading query audio file: $e');
      throw Exception('Error downloading query audio file: $e');
    }
  }
}

final queryAudioRepositoryProvider = Provider((ref) => QueryAudioRepository());
