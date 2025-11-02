import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for WiFi settings management
class WiFiService {
  final Dio dio;
  final String baseUrl;

  WiFiService({required this.dio, this.baseUrl = 'http://192.168.1.254/'});

  /// Get current WiFi SSID and passphrase
  Future<WiFiResponse?> getWiFiSettings() async {
    try {
      final response = await dio
          .get('${baseUrl}?custom=1&cmd=3029')
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: baseUrl),
                message: 'WiFi settings fetch timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final wifiResponse = WiFiResponse.fromXml(response.data as String);
        developer.log(
          'WiFi settings retrieved: SSID=${wifiResponse.ssid}',
          name: 'WiFiService',
        );
        return wifiResponse;
      }
      return null;
    } catch (e) {
      developer.log('Error getting WiFi settings: $e', name: 'WiFiService');
      return null;
    }
  }

  /// Set WiFi SSID
  /// [ssid] - WiFi SSID (max 32 bytes)
  Future<WiFiSetResponse> setSSID(String ssid) async {
    try {
      if (ssid.isEmpty) {
        return WiFiSetResponse(
          cmd: 3003,
          status: -1,
          message: 'SSID cannot be empty',
        );
      }

      if (ssid.length > 32) {
        return WiFiSetResponse(
          cmd: 3003,
          status: -1,
          message: 'SSID must be max 32 characters',
        );
      }

      final url = '${baseUrl}?custom=1&cmd=3003&str=$ssid';
      final response = await dio
          .get(url)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: url),
                message: 'SSID set timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final result = WiFiSetResponse.fromXml(response.data as String, 3003);
        developer.log(
          'SSID set ${result.isSuccess ? 'successful' : 'failed'}: $ssid',
          name: 'WiFiService',
        );
        return result;
      }

      return WiFiSetResponse(
        cmd: 3003,
        status: -1,
        message: 'Invalid response from camera',
      );
    } catch (e) {
      developer.log('Error setting SSID: $e', name: 'WiFiService');
      return WiFiSetResponse(cmd: 3003, status: -1, message: 'Error: $e');
    }
  }

  /// Set WiFi passphrase
  /// [passphrase] - WiFi passphrase (max 26 bytes)
  Future<WiFiSetResponse> setPassphrase(String passphrase) async {
    try {
      if (passphrase.length > 26) {
        return WiFiSetResponse(
          cmd: 3004,
          status: -1,
          message: 'Passphrase must be max 26 characters',
        );
      }

      final url = '${baseUrl}?custom=1&cmd=3004&str=$passphrase';
      final response = await dio
          .get(url)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: url),
                message: 'Passphrase set timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final result = WiFiSetResponse.fromXml(response.data as String, 3004);
        developer.log(
          'Passphrase set ${result.isSuccess ? 'successful' : 'failed'}',
          name: 'WiFiService',
        );
        return result;
      }

      return WiFiSetResponse(
        cmd: 3004,
        status: -1,
        message: 'Invalid response from camera',
      );
    } catch (e) {
      developer.log('Error setting passphrase: $e', name: 'WiFiService');
      return WiFiSetResponse(cmd: 3004, status: -1, message: 'Error: $e');
    }
  }

  /// Set both SSID and passphrase
  Future<(WiFiSetResponse ssidResponse, WiFiSetResponse passphraseResponse)>
  setWiFiSettings(String ssid, String passphrase) async {
    final ssidResult = await setSSID(ssid);

    if (!ssidResult.isSuccess) {
      return (
        ssidResult,
        WiFiSetResponse(
          cmd: 3004,
          status: -1,
          message: 'Skipped due to SSID failure',
        ),
      );
    }

    final passphraseResult = await setPassphrase(passphrase);
    return (ssidResult, passphraseResult);
  }
}
