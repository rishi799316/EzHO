import 'dart:typed_data';
import 'package:http/http.dart' as http;

// Cloudinary Configuration
// Sign up for free at: https://cloudinary.com/users/register/free
// Free tier includes: 25 GB storage, 25 GB bandwidth, unlimited requests
const String CLOUDINARY_CLOUD_NAME = 'djm1pyx5i';
const String CLOUDINARY_UPLOAD_PRESET = 'gamified_learning'; // Create this preset in Cloudinary dashboard
const String CLOUDINARY_API_URL = 'https://api.cloudinary.com/v1_1/$CLOUDINARY_CLOUD_NAME/image/upload';

class CloudinaryService {
  /// Upload image bytes to Cloudinary
  /// Returns the secure public URL of the uploaded image
  static Future<String> uploadImage({
    required Uint8List bytes,
    required String fileName,
    required String folder,
  }) async {
    print('[CLOUDINARY] Starting upload: fileName=$fileName, folder=$folder');
    print('[CLOUDINARY] File size: ${bytes.length} bytes');

    try {
      final request = http.MultipartRequest('POST', Uri.parse(CLOUDINARY_API_URL));

      // Add file
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );

      // Add upload preset (must be created in Cloudinary dashboard)
      request.fields['upload_preset'] = CLOUDINARY_UPLOAD_PRESET;

      // Add folder/tag for organization
      request.fields['folder'] = folder;
      request.fields['tags'] = folder;

      print('[CLOUDINARY] Sending multipart request...');
      final response = await request.send().timeout(
        const Duration(minutes: 2),
        onTimeout: () {
          throw TimeoutException('Cloudinary upload timed out after 2 minutes');
        },
      );

      print('[CLOUDINARY] Response status: ${response.statusCode}');

      if (response.statusCode != 200) {
        final responseBody = await response.stream.bytesToString();
        print('[CLOUDINARY] Upload failed: $responseBody');
        throw Exception('Cloudinary upload failed with status ${response.statusCode}: $responseBody');
      }

      final responseData = await response.stream.bytesToString();
      print('[CLOUDINARY] Upload response: $responseData');

      // Parse the response to get the secure_url
      // The response is JSON like: {"public_id": "...", "secure_url": "https://...", ...}
      final jsonResponse = _parseJsonResponse(responseData);
      final secureUrl = jsonResponse['secure_url'] as String?;

      if (secureUrl == null || secureUrl.isEmpty) {
        throw Exception('Cloudinary response missing secure_url');
      }

      print('[CLOUDINARY] Upload successful: $secureUrl');
      return secureUrl;
    } catch (e) {
      print('[CLOUDINARY] Upload error: $e');
      rethrow;
    }
  }

  /// Simple JSON parser (to avoid adding json_serializable dependency)
  static Map<String, dynamic> _parseJsonResponse(String jsonString) {
    // Basic JSON parsing for the fields we need
    final result = <String, dynamic>{};

    // Extract secure_url
    final secureUrlMatch = RegExp(r'"secure_url"\s*:\s*"([^"]+)"').firstMatch(jsonString);
    if (secureUrlMatch != null) {
      result['secure_url'] = secureUrlMatch.group(1);
    }

    // Extract public_id
    final publicIdMatch = RegExp(r'"public_id"\s*:\s*"([^"]+)"').firstMatch(jsonString);
    if (publicIdMatch != null) {
      result['public_id'] = publicIdMatch.group(1);
    }

    return result;
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}
