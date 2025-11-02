import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:mosfet2/http/model.dart';

/// Service for file operations
class FileService {
  final Dio dio;
  final String baseUrl;

  FileService({required this.dio, this.baseUrl = 'http://192.168.1.254/'});

  /// Get list of all files from camera storage
  /// Command: CMD 3015
  /// Note: This command only works in playback mode
  /// Files are sorted by creation time
  /// Returns: List of files with metadata (name, size, timestamp, path)
  Future<FileListResponse?> getFileList() async {
    try {
      final response = await dio
          .get('${baseUrl}?custom=1&cmd=3015')
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw DioException(
                requestOptions: RequestOptions(path: baseUrl),
                message: 'File list fetch timeout',
              );
            },
          );

      if (response.statusCode == 200 && response.data is String) {
        final fileListResponse = FileListResponse.fromXml(
          response.data as String,
        );
        developer.log(
          'File list retrieved: ${fileListResponse.files.length} files found',
          name: 'FileService',
        );
        return fileListResponse;
      }
      return null;
    } catch (e) {
      developer.log('Error getting file list: $e', name: 'FileService');
      return null;
    }
  }

  /// Get videos only from the file list
  Future<List<CameraFile>> getVideoList() async {
    final fileList = await getFileList();
    if (fileList != null) {
      return fileList.files.where((f) => f.isVideo).toList();
    }
    return [];
  }

  /// Get photos only from the file list
  Future<List<CameraFile>> getPhotoList() async {
    final fileList = await getFileList();
    if (fileList != null) {
      return fileList.files.where((f) => f.isPhoto).toList();
    }
    return [];
  }
}
