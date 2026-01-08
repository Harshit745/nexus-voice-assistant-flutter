import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class GeminiService {
  static const String _model = 'gemini-2.0-flash';
  static const String _apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  Future<String> getResponse(String input) async {
    if (ApiKeys.geminiApiKey.isEmpty) {
      throw Exception('Gemini API key not found. Use --dart-define.');
    }

    final uri = Uri.parse('$_apiUrl?key=${ApiKeys.geminiApiKey}');

    final response = await http.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": input}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"]
          ?? "No response from Gemini.";
    } else {
      throw Exception(
        'Gemini API error ${response.statusCode}: ${response.body}',
      );
    }
  }
}
