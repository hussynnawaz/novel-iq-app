import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {
  CloudinaryService({String? cloudName, String? uploadPreset})
      : _cloudName = cloudName ?? const String.fromEnvironment('CLOUDINARY_CLOUD_NAME', defaultValue: 'nrnnge9k'),
        _uploadPreset = uploadPreset ?? const String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET', defaultValue: 'noveliq_unsigned');

  final String _cloudName;
  final String _uploadPreset;

  /// Uploads a file to Cloudinary using an UNSIGNED upload preset.
  /// Do NOT put Cloudinary API secrets in the mobile app.
  /// Create an unsigned preset in Cloudinary dashboard (Settings > Upload > Upload presets).
  Future<CloudinaryUploadResult> uploadFile({
    required File file,
    required String fileName,
    required String folder,
    void Function(double progress)? onProgress,
  }) async {
    final uri = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/auto/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = folder
      ..files.add(await http.MultipartFile.fromPath('file', file.path, filename: fileName));

    final streamed = await request.send();
    // Basic progress isn't available from MultipartRequest; report indeterminate start/end.
    onProgress?.call(0.2);
    final body = await streamed.stream.bytesToString();
    onProgress?.call(0.9);
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      String message = 'Upload failed (${streamed.statusCode}).';
      try {
        final decoded = json.decode(body) as Map<String, dynamic>;
        message = (decoded['error']?['message'] ?? message).toString();
      } catch (_) {}
      throw Exception(message);
    }
    final decoded = json.decode(body) as Map<String, dynamic>;
    onProgress?.call(1.0);
    return CloudinaryUploadResult(
      secureUrl: (decoded['secure_url'] ?? '').toString(),
      publicId: (decoded['public_id'] ?? '').toString(),
      resourceType: (decoded['resource_type'] ?? '').toString(),
      bytes: (decoded['bytes'] ?? 0) as int,
      originalFilename: (decoded['original_filename'] ?? fileName).toString(),
    );
  }
}

class CloudinaryUploadResult {
  final String secureUrl;
  final String publicId;
  final String resourceType;
  final int bytes;
  final String originalFilename;
  const CloudinaryUploadResult({required this.secureUrl, required this.publicId, required this.resourceType, required this.bytes, required this.originalFilename});
}
