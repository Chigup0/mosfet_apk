import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for firmware version management
class FirmwareService {
  final Dio dio;
  final String baseUrl;

  FirmwareService({required this.dio, this.baseUrl = 'http://192.168.1.254/'});

  /// Get firmware version from camera
  /// Command: CMD 3012
  /// Returns: Project version string (e.g., "ECOSDEMO00010027")
  Future<VersionResponse?> getFirmwareVersion() async {
    try {
      final response = await dio
          .get('${baseUrl}?custom=1&cmd=3012')
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: baseUrl),
                message: 'Firmware version fetch timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final versionResponse = VersionResponse.fromXml(
          response.data as String,
        );
        developer.log(
          'Firmware version retrieved: ${versionResponse.version}',
          name: 'FirmwareService',
        );
        return versionResponse;
      }
      return null;
    } catch (e) {
      developer.log(
        'Error getting firmware version: $e',
        name: 'FirmwareService',
      );
      return null;
    }
  }
}
