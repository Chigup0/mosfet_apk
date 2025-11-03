import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:xml/xml.dart' as xml;

/// Base response model for all camera API responses
class CameraResponse {
  final int cmd;
  final int status;
  final String? rawXml;

  CameraResponse({required this.cmd, required this.status, this.rawXml});

  bool get isSuccess => status == 0;

  factory CameraResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final cmdElement = root.findElements('Cmd').firstOrNull;
      final statusElement = root.findElements('Status').firstOrNull;

      final cmd = int.tryParse(cmdElement?.innerText ?? '0') ?? 0;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      return CameraResponse(cmd: cmd, status: status, rawXml: xmlString);
    } catch (e) {
      developer.log('Error parsing CameraResponse: $e');
      return CameraResponse(cmd: 0, status: -1, rawXml: xmlString);
    }
  }
}

/// Heartbeat response - used to check if device is alive
class HeartbeatResponse extends CameraResponse {
  HeartbeatResponse({required int status}) : super(cmd: 3016, status: status);

  factory HeartbeatResponse.fromXml(String xmlString) {
    final baseResponse = CameraResponse.fromXml(xmlString);
    return HeartbeatResponse(status: baseResponse.status);
  }
}

/// Firmware version response
class VersionResponse extends CameraResponse {
  final String? version;

  VersionResponse({required int status, this.version})
    : super(cmd: 3012, status: status);

  factory VersionResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      // Look for version string in <String> element (cmd 3012 returns version in String field)
      final versionElement = root.findElements('String').firstOrNull;
      final version = versionElement?.innerText;

      return VersionResponse(status: status, version: version);
    } catch (e) {
      developer.log('Error parsing VersionResponse: $e');
      return VersionResponse(status: -1);
    }
  }
}

/// Date/Time sync response
class DateTimeResponse extends CameraResponse {
  final bool isDateSet;
  final bool isTimeSet;

  DateTimeResponse({
    required int cmd,
    required int status,
    this.isDateSet = false,
    this.isTimeSet = false,
  }) : super(cmd: cmd, status: status);

  factory DateTimeResponse.fromXml(String xmlString, int cmdType) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      return DateTimeResponse(
        cmd: cmdType,
        status: status,
        isDateSet: cmdType == 3005 && status == 0,
        isTimeSet: cmdType == 3006 && status == 0,
      );
    } catch (e) {
      developer.log('Error parsing DateTimeResponse: $e');
      return DateTimeResponse(cmd: cmdType, status: -1);
    }
  }
}

/// Format SD Card response
class FormatResponse extends CameraResponse {
  final bool isFormatting;

  FormatResponse({required int status, this.isFormatting = false})
    : super(cmd: 3010, status: status);

  factory FormatResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      return FormatResponse(status: status, isFormatting: status == 0);
    } catch (e) {
      developer.log('Error parsing FormatResponse: $e');
      return FormatResponse(status: -1);
    }
  }
}

/// System reset response
class SystemResetResponse extends CameraResponse {
  final bool isResetSuccessful;

  SystemResetResponse({required int status, this.isResetSuccessful = false})
    : super(cmd: 3011, status: status);

  factory SystemResetResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      return SystemResetResponse(
        status: status,
        isResetSuccessful: status == 0,
      );
    } catch (e) {
      developer.log('Error parsing SystemResetResponse: $e');
      return SystemResetResponse(status: -1);
    }
  }
}

/// WiFi settings response
class WiFiResponse extends CameraResponse {
  final String? ssid;
  final String? passphrase;

  WiFiResponse({required int status, this.ssid, this.passphrase})
    : super(cmd: 3029, status: status);

  factory WiFiResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      // WiFi response doesn't have Status element, so default to 0 (success)
      // if we can parse SSID and Passphrase successfully
      final ssidElement = root.findElements('SSID').firstOrNull;
      final passphraseElement = root.findElements('Passphrase').firstOrNull;

      // Success if we have at least SSID
      final status = (ssidElement != null) ? 0 : -1;

      return WiFiResponse(
        status: status,
        ssid: ssidElement?.innerText,
        passphrase: passphraseElement?.innerText,
      );
    } catch (e) {
      developer.log('Error parsing WiFiResponse: $e');
      return WiFiResponse(status: -1);
    }
  }
}

/// WiFi SSID/Passphrase set response
class WiFiSetResponse extends CameraResponse {
  final String? message;

  WiFiSetResponse({required int cmd, required int status, this.message})
    : super(cmd: cmd, status: status);

  factory WiFiSetResponse.fromXml(String xmlString, int cmdType) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      final message = status == 0
          ? 'Successfully updated'
          : 'Failed to update (status: $status)';

      return WiFiSetResponse(cmd: cmdType, status: status, message: message);
    } catch (e) {
      developer.log('Error parsing WiFiSetResponse: $e');
      return WiFiSetResponse(
        cmd: cmdType,
        status: -1,
        message: 'Parse error: $e',
      );
    }
  }
}

/// Battery level response
class BatteryResponse extends CameraResponse {
  final int? batteryLevel;

  BatteryResponse({required int status, this.batteryLevel})
    : super(cmd: 3019, status: status);

  factory BatteryResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      final levelElement = root.findElements('Level').firstOrNull;
      final level = int.tryParse(levelElement?.innerText ?? '-1');

      return BatteryResponse(status: status, batteryLevel: level);
    } catch (e) {
      developer.log('Error parsing BatteryResponse: $e');
      return BatteryResponse(status: -1);
    }
  }
}

/// System status response
class SystemStatusResponse extends CameraResponse {
  final String? mode;
  final String? state;
  final Map<String, String> additionalInfo;

  SystemStatusResponse({
    required int status,
    this.mode,
    this.state,
    this.additionalInfo = const {},
  }) : super(cmd: 3014, status: status);

  factory SystemStatusResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      final modeElement = root.findElements('Mode').firstOrNull;
      final stateElement = root.findElements('State').firstOrNull;

      final additionalInfo = <String, String>{};
      for (final child in root.children.whereType<xml.XmlElement>()) {
        if (child.name.local != 'Cmd' &&
            child.name.local != 'Status' &&
            child.name.local != 'Mode' &&
            child.name.local != 'State') {
          additionalInfo[child.name.local] = child.innerText;
        }
      }

      return SystemStatusResponse(
        status: status,
        mode: modeElement?.innerText,
        state: stateElement?.innerText,
        additionalInfo: additionalInfo,
      );
    } catch (e) {
      developer.log('Error parsing SystemStatusResponse: $e');
      return SystemStatusResponse(status: -1);
    }
  }
}

/// Sound recording response
class SoundRecordingResponse extends CameraResponse {
  final bool? isEnabled;

  SoundRecordingResponse({required int status, this.isEnabled})
    : super(cmd: 2007, status: status);

  factory SoundRecordingResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      return SoundRecordingResponse(status: status, isEnabled: status == 0);
    } catch (e) {
      developer.log('Error parsing SoundRecordingResponse: $e');
      return SoundRecordingResponse(status: -1);
    }
  }
}

/// Video resolution response
class VideoResolutionResponse extends CameraResponse {
  final String? resolution;
  final int? width;
  final int? height;

  VideoResolutionResponse({
    required int status,
    this.resolution,
    this.width,
    this.height,
  }) : super(cmd: 2010, status: status);

  factory VideoResolutionResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      final resElement = root.findElements('Resolution').firstOrNull;
      final widthElement = root.findElements('Width').firstOrNull;
      final heightElement = root.findElements('Height').firstOrNull;

      return VideoResolutionResponse(
        status: status,
        resolution: resElement?.innerText,
        width: int.tryParse(widthElement?.innerText ?? ''),
        height: int.tryParse(heightElement?.innerText ?? ''),
      );
    } catch (e) {
      developer.log('Error parsing VideoResolutionResponse: $e');
      return VideoResolutionResponse(status: -1);
    }
  }
}

/// Disk space response
class DiskSpaceResponse extends CameraResponse {
  final int? freeSpace; // in bytes
  final int? totalSpace; // in bytes

  DiskSpaceResponse({required int status, this.freeSpace, this.totalSpace})
    : super(cmd: 3017, status: status);

  factory DiskSpaceResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final statusElement = root.findElements('Status').firstOrNull;
      final status = int.tryParse(statusElement?.innerText ?? '-1') ?? -1;

      final freeElement = root.findElements('Free').firstOrNull;
      final totalElement = root.findElements('Total').firstOrNull;

      return DiskSpaceResponse(
        status: status,
        freeSpace: int.tryParse(freeElement?.innerText ?? ''),
        totalSpace: int.tryParse(totalElement?.innerText ?? ''),
      );
    } catch (e) {
      developer.log('Error parsing DiskSpaceResponse: $e');
      return DiskSpaceResponse(status: -1);
    }
  }

  String get freeSpaceGB => freeSpace != null
      ? '${(freeSpace! / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB'
      : 'Unknown';

  String get totalSpaceGB => totalSpace != null
      ? '${(totalSpace! / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB'
      : 'Unknown';
}

/// Response factory for creating appropriate response objects
class ResponseFactory {
  static CameraResponse createResponse(int cmd, String xmlString) {
    switch (cmd) {
      case 3016:
        return HeartbeatResponse.fromXml(xmlString);
      case 3012:
        return VersionResponse.fromXml(xmlString);
      case 3005:
      case 3006:
        return DateTimeResponse.fromXml(xmlString, cmd);
      case 3010:
        return FormatResponse.fromXml(xmlString);
      case 3029:
        return WiFiResponse.fromXml(xmlString);
      case 3019:
        return BatteryResponse.fromXml(xmlString);
      case 3014:
        return SystemStatusResponse.fromXml(xmlString);
      case 2007:
        return SoundRecordingResponse.fromXml(xmlString);
      case 2010:
        return VideoResolutionResponse.fromXml(xmlString);
      case 3017:
      case 3039:
        return DiskSpaceResponse.fromXml(xmlString);
      default:
        return CameraResponse.fromXml(xmlString);
    }
  }
}

/// File information model
class CameraFile {
  final String name;
  final String path;
  final int size;
  final int timecode;
  final String time;
  final int attr;

  CameraFile({
    required this.name,
    required this.path,
    required this.size,
    required this.timecode,
    required this.time,
    required this.attr,
  });

  /// Check if file is a video based on extension
  bool get isVideo =>
      name.toLowerCase().endsWith('.mov') ||
      name.toLowerCase().endsWith('.avi') ||
      name.toLowerCase().endsWith('.mp4');

  /// Check if file is a photo based on extension
  bool get isPhoto =>
      name.toLowerCase().endsWith('.jpg') ||
      name.toLowerCase().endsWith('.jpeg') ||
      name.toLowerCase().endsWith('.png');

  /// Format file size in human readable format
  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(2)} KB';
    if (size < 1024 * 1024 * 1024)
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// Get file type icon name
  String get fileTypeIcon => isVideo
      ? 'videocam'
      : isPhoto
      ? 'image'
      : 'description';
}

/// File list response - lists all files from camera storage
class FileListResponse extends CameraResponse {
  final List<CameraFile> files;

  FileListResponse({required int status, this.files = const []})
    : super(cmd: 3015, status: status);

  factory FileListResponse.fromXml(String xmlString) {
    try {
      final document = xml.XmlDocument.parse(xmlString);
      final root = document.rootElement;

      final files = <CameraFile>[];

      // Find all ALLFile elements
      for (final allFileElement in root.findElements('ALLFile')) {
        // Find File element within each ALLFile
        final fileElement = allFileElement.findElements('File').firstOrNull;
        if (fileElement != null) {
          final name =
              fileElement.findElements('NAME').firstOrNull?.innerText ?? '';
          final path =
              fileElement.findElements('FPATH').firstOrNull?.innerText ?? '';
          final sizeStr =
              fileElement.findElements('SIZE').firstOrNull?.innerText ?? '0';
          final size = int.tryParse(sizeStr) ?? 0;
          final timecodeStr =
              fileElement.findElements('TIMECODE').firstOrNull?.innerText ??
              '0';
          final timecode = int.tryParse(timecodeStr) ?? 0;
          final time =
              fileElement.findElements('TIME').firstOrNull?.innerText ?? '';
          final attrStr =
              fileElement.findElements('ATTR').firstOrNull?.innerText ?? '0';
          final attr = int.tryParse(attrStr) ?? 0;

          files.add(
            CameraFile(
              name: name,
              path: path,
              size: size,
              timecode: timecode,
              time: time,
              attr: attr,
            ),
          );
        }
      }

      return FileListResponse(status: 0, files: files);
    } catch (e) {
      developer.log('Error parsing FileListResponse: $e');
      return FileListResponse(status: -1);
    }
  }
}

/// Screennail (thumbnail) response
/// Contains JPG image data for file preview
class ScreennailResponse {
  final int status;
  final Uint8List? imageData;
  final String? errorMessage;

  ScreennailResponse({required this.status, this.imageData, this.errorMessage});

  bool get isSuccess => status == 0;

  /// Get error message based on status code
  String get statusMessage {
    switch (status) {
      case 0:
        return 'Success';
      case -1:
        return 'File not found';
      case -2:
        return 'EXIF error';
      case -3:
        return 'No buffer';
      default:
        return 'Unknown error (status: $status)';
    }
  }
}
