import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for storage formatting operations
class FormatService {
  final Dio dio;
  final String baseUrl;

  FormatService({required this.dio, this.baseUrl = 'http://192.168.1.254/'});

  /// Format types for storage operations
  static const int formatSDCard = 1; // Format SD card
  static const int formatNandFlash = 0; // Format NAND/SPI flash

  /// Format storage device
  /// Command: CMD 3010
  /// [formatType] - 1 for SD card, 0 for NAND/SPI flash
  /// Returns: Format status response
  Future<FormatResponse?> formatStorage({int formatType = formatSDCard}) async {
    try {
      // Validate format type
      if (formatType != formatSDCard && formatType != formatNandFlash) {
        return FormatResponse(status: -1, isFormatting: false);
      }

      final response = await dio
          .get('${baseUrl}?custom=1&cmd=3010&par=$formatType')
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: baseUrl),
                message: 'Format storage timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final formatResponse = FormatResponse.fromXml(response.data as String);
        developer.log(
          'Storage format ${formatResponse.isFormatting ? 'successful' : 'failed'} (type: $formatType)',
          name: 'FormatService',
        );
        return formatResponse;
      }
      return null;
    } catch (e) {
      developer.log('Error formatting storage: $e', name: 'FormatService');
      return null;
    }
  }

  /// Format SD card (convenience method)
  Future<FormatResponse?> formatCardStorage() =>
      formatStorage(formatType: formatSDCard);

  /// Format NAND/SPI flash (convenience method)
  Future<FormatResponse?> formatFlashStorage() =>
      formatStorage(formatType: formatNandFlash);
}
