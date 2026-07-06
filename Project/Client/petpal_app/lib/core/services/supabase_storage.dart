import 'dart:io';


class SupabaseStorage {
  static const String _projectId = '';
  static const String _bucket = '';

  // Service Role Key
  static const String _serviceKey = '';

  static String get _baseUrl => 'https://$_projectId.supabase.co';

  static Future<String> upload(File file, {String folder = 'general'}) async {
    if (_serviceKey == '') {
      throw SupabaseStorageNotConfiguredException();
    }

    final ext = file.path.split('.').last.toLowerCase();
    final name = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final path = '$folder/$name';
    final url = '$_baseUrl/storage/v1/object/$_bucket/$path';

    final bytes = await file.readAsBytes();
    final mimeType = _mime(ext);

    final client = HttpClient();
    try {
      final request = await client.putUrl(Uri.parse(url));
      request.headers.set('Authorization', 'Bearer $_serviceKey');
      request.headers.set('Content-Type', mimeType);
      request.headers.set('Content-Length', bytes.length.toString());
      request.add(bytes);
      final response = await request.close();
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw SupabaseStorageException(
            'Upload failed with status ${response.statusCode}');
      }
    } finally {
      client.close();
    }

    return '$_baseUrl/storage/v1/object/public/$_bucket/$path';
  }

  static String _mime(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      case 'png':  return 'image/png';
      case 'gif':  return 'image/gif';
      case 'webp': return 'image/webp';
      default:     return 'image/jpeg';
    }
  }
}

class SupabaseStorageNotConfiguredException implements Exception {
  @override
  String toString() =>
      'Supabase Storage no está configurado. '
      'Edita supabase_storage.dart y añade tu Service Role Key.';
}

class SupabaseStorageException implements Exception {
  final String message;
  SupabaseStorageException(this.message);
  @override
  String toString() => message;
}
