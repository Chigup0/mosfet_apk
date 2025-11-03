import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for file thumbnail/screennail operations
class ScreennailService {
  final Dio dio;
  final String baseUrl;

  ScreennailService({
    required this.dio,
    this.baseUrl = 'http://192.168.1.254/',
  });

  /// Get screennail (thumbnail) for a file
  /// Returns JPG image data for the file preview
  /// For videos, returns the first frame
  /// Command: CMD 4002 (embedded in file path)
  ///
  /// [filePath] - The file path from camera (e.g., A:\NOVATEK\PHOTO\file.JPG or A:\NOVATEK\MOVIE\file.MOV)
  Future<ScreennailResponse?> getScreennail(String filePath) async {
    try {
      // Convert camera path to URL format
      // Input: A:\NOVATEK\PHOTO\file.JPG or A:\NOVATEK\MOVIE\file.MOV
      // Output: http://192.168.1.254/NOVATEK/PHOTO/file.JPG
      // Remove 'A:\' prefix and replace backslashes with forward slashes
      String urlPath = filePath.replaceFirst('A:\\', '').replaceAll('\\', '/');

      final url = '$baseUrl$urlPath?custom=1&cmd=4002';

      developer.log(
        'Fetching screennail from: $url',
        name: 'ScreennailService',
      );

      final response = await dio
          .get<dynamic>(url, options: Options(responseType: ResponseType.bytes))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: url),
                message: 'Screennail fetch timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is Uint8List) {
        final imageData = response.data as Uint8List;

        developer.log(
          'Response received: ${imageData.length} bytes',
          name: 'ScreennailService',
        );

        // Check if response is XML error or image data
        if (_isXmlError(imageData)) {
          final status = _parseErrorStatus(imageData);
          developer.log(
            'Screennail error response - Status: $status',
            name: 'ScreennailService',
          );
          return ScreennailResponse(status: status);
        }

        // Success - return JPG image data
        developer.log(
          'Screennail retrieved successfully: ${imageData.length} bytes',
          name: 'ScreennailService',
        );
        return ScreennailResponse(status: 0, imageData: imageData);
      }

      developer.log(
        'Unexpected status code: ${response.statusCode}',
        name: 'ScreennailService',
      );
      return null;
    } catch (e) {
      developer.log('Error getting screennail: $e', name: 'ScreennailService');
      return null;
    }
  }

  /// Check if response data is XML error message
  bool _isXmlError(Uint8List data) {
    // JPG files start with FF D8 FF (magic bytes)
    // XML typically starts with '<' or has BOM
    if (data.isEmpty) return false;

    // Check for JPG magic bytes
    const int jpgMarker1 = 0xFF;
    const int jpgMarker2 = 0xD8;
    const int jpgMarker3 = 0xFF;

    if (data[0] == jpgMarker1 && data[1] == jpgMarker2) {
      if (data[2] == jpgMarker3) {
        return false; // This is valid JPG data
      }
    }

    // Check if it looks like XML
    try {
      final str = String.fromCharCodes(data);
      return str.trim().startsWith('<?xml') || str.trim().startsWith('<');
    } catch (e) {
      developer.log('Error checking XML: $e', name: 'ScreennailService');
      return false;
    }
  }

  /// Parse error status from XML response
  int _parseErrorStatus(Uint8List data) {
    try {
      final str = String.fromCharCodes(data);
      if (str.contains('<Status>')) {
        final startIndex = str.indexOf('<Status>') + 8;
        final endIndex = str.indexOf('</Status>');
        final statusStr = str.substring(startIndex, endIndex).trim();
        return int.tryParse(statusStr) ?? -1;
      }
    } catch (e) {
      developer.log('Error parsing screennail error status: $e');
    }
    return -1;
  }
}
