import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for synchronizing device date and time with camera
class DateTimeService {
  final Dio dio;
  final String baseUrl;

  DateTimeService({required this.dio, this.baseUrl = 'http://192.168.1.254/'});

  /// Sync current device date and time with camera
  /// Returns a tuple of (dateSuccess, timeSuccess)
  Future<(bool dateSuccess, bool timeSuccess)> syncDateTime() async {
    final now = DateTime.now();
    return syncDateTimeWithDateTime(now);
  }

  /// Sync specific date and time with camera
  /// [dateTime] - The date/time to sync with camera
  /// Returns a tuple of (dateSuccess, timeSuccess)
  Future<(bool dateSuccess, bool timeSuccess)> syncDateTimeWithDateTime(
    DateTime dateTime,
  ) async {
    try {
      // Sync date
      final dateSuccess = await _setDate(dateTime);
      developer.log(
        'Date sync ${dateSuccess ? 'successful' : 'failed'}: ${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}',
        name: 'DateTimeService',
      );

      // Sync time
      final timeSuccess = await _setTime(dateTime);
      developer.log(
        'Time sync ${timeSuccess ? 'successful' : 'failed'}: ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}',
        name: 'DateTimeService',
      );

      return (dateSuccess, timeSuccess);
    } catch (e) {
      developer.log('Error syncing date/time: $e', name: 'DateTimeService');
      return (false, false);
    }
  }

  /// Set camera date
  /// [date] - The date to set (uses year, month, day)
  /// Returns true if successful
  Future<bool> _setDate(DateTime date) async {
    try {
      final url = baseUrl + _buildSetDateUrl(date);
      final response = await dio
          .get(url)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: url),
                message: 'Date sync timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final dateResponse = DateTimeResponse.fromXml(
          response.data as String,
          3005,
        );
        return dateResponse.isSuccess;
      }
      return false;
    } catch (e) {
      developer.log('Error setting date: $e', name: 'DateTimeService');
      return false;
    }
  }

  /// Set camera time
  /// [time] - The time to set (uses hour, minute, second)
  /// Returns true if successful
  Future<bool> _setTime(DateTime time) async {
    try {
      final url = baseUrl + _buildSetTimeUrl(time);
      final response = await dio
          .get(url)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: url),
                message: 'Time sync timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final timeResponse = DateTimeResponse.fromXml(
          response.data as String,
          3006,
        );
        return timeResponse.isSuccess;
      }
      return false;
    } catch (e) {
      developer.log('Error setting time: $e', name: 'DateTimeService');
      return false;
    }
  }

  /// Set only the date, using current time
  /// [date] - The date to set
  /// Returns true if successful
  Future<bool> setDateOnly(DateTime date) async {
    try {
      return await _setDate(date);
    } catch (e) {
      developer.log('Error setting date only: $e', name: 'DateTimeService');
      return false;
    }
  }

  /// Set only the time, using current date
  /// [time] - The time to set (hour, minute, second)
  /// Returns true if successful
  Future<bool> setTimeOnly(DateTime time) async {
    try {
      return await _setTime(time);
    } catch (e) {
      developer.log('Error setting time only: $e', name: 'DateTimeService');
      return false;
    }
  }

  /// Validate date format (yyyy-MM-dd)
  static bool isValidDateFormat(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length != 3) return false;

      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      if (year < 2000 || year > 2099) return false;
      if (month < 1 || month > 12) return false;
      if (day < 1 || day > 31) return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Validate time format (hh:mm:ss)
  static bool isValidTimeFormat(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length != 3) return false;

      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final second = int.parse(parts[2]);

      if (hour < 0 || hour > 23) return false;
      if (minute < 0 || minute > 59) return false;
      if (second < 0 || second > 59) return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Parse date string (yyyy-MM-dd) to DateTime
  static DateTime? parseDateString(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length != 3) return null;

      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }

  /// Parse time string (hh:mm:ss) to Duration
  static Duration? parseTimeString(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length != 3) return null;

      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final second = int.parse(parts[2]);

      return Duration(hours: hour, minutes: minute, seconds: second);
    } catch (e) {
      return null;
    }
  }

  /// Build URL for setting date on camera
  /// Formats date as: ?custom=1&cmd=3005&str=yyyy-MM-dd
  String _buildSetDateUrl(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final dateStr = '$year-$month-$day';
    return '?custom=1&cmd=3005&str=$dateStr';
  }

  /// Build URL for setting time on camera
  /// Formats time as: ?custom=1&cmd=3006&str=hh:mm:ss
  String _buildSetTimeUrl(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final second = time.second.toString().padLeft(2, '0');
    final timeStr = '$hour:$minute:$second';
    return '?custom=1&cmd=3006&str=$timeStr';
  }
}
