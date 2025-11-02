import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for system reset operations
class SystemResetService {
  final Dio dio;
  final String baseUrl;

  SystemResetService({
    required this.dio,
    this.baseUrl = 'http://192.168.1.254/',
  });

  /// Reset all system settings to default
  /// Command: CMD 3011
  /// Returns: Reset status response
  /// Note: After reset, all settings will return to their default values
  /// (as decided by the project firmware)
  Future<SystemResetResponse?> resetSystem() async {
    try {
      final response = await dio
          .get('${baseUrl}?custom=1&cmd=3011')
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: baseUrl),
                message: 'System reset timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final resetResponse = SystemResetResponse.fromXml(
          response.data as String,
        );
        developer.log(
          'System reset ${resetResponse.isResetSuccessful ? 'successful' : 'failed'}',
          name: 'SystemResetService',
        );
        return resetResponse;
      }
      return null;
    } catch (e) {
      developer.log('Error resetting system: $e', name: 'SystemResetService');
      return null;
    }
  }
}
