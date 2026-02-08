import 'dart:convert';
import 'package:http/http.dart' as http;

const functionUrl = "https://analyze-bmaoeqx32a-uc.a.run.app";

Future<Map<String, dynamic>> analyzeImage({
  required String imageBase64,
  required String mimeType,
}) async {
  final res = await http.post(
    Uri.parse(functionUrl),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "imageBase64": imageBase64,
      "mimeType": mimeType,
    }),
  );

  if (res.statusCode != 200) {
    throw Exception(res.body);
  }

  final decoded = jsonDecode(res.body) as Map<String, dynamic>;
  print("RAW API RESPONSE: $decoded");
  return decoded;
}

