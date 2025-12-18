import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../utils/constant.dart';

class LoginRepository {
  Future<String> signUp(String username) async {
    final url = Uri.parse('$baseUrl/user');

    try {
      final response = await http.post(
        url,
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
        },
        body: jsonEncode(
          {
            'username': username,
          },
        ),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Signup failed: ${response.statusCode} ${response.reasonPhrase}',
        );
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      return body;
    } catch (e) {
      throw Exception('Signup failed: $e');
    }
  }
}

final loginRepositoryProvider = Provider((ref) => LoginRepository());
