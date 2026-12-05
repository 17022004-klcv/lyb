import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryDatasource {
  final String cloudName;
  final String uploadPreset;
  final http.Client _client;

  CloudinaryDatasource({
    required this.cloudName,
    required this.uploadPreset,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<String> subirImagen(File archivoImagen) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        await http.MultipartFile.fromPath('file', archivoImagen.path),
      );

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Error al subir imagen a Cloudinary (${response.statusCode}): ${response.body}',
      );
    }

    final jsonBody = json.decode(response.body) as Map<String, dynamic>;
    final secureUrl = jsonBody['secure_url'] as String?;

    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary no devolvió secure_url');
    }

    return secureUrl;
  }
}
