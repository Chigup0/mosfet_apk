class DeviceErrorCodes {
  static const int success = 0;
  static const int unknownCommand = 1;
  static const int invalidParameter = 2;
  static const int operationFailed = 3;
  static const int busy = 4;
  static const int unsupported = 5;
  static const int timeout = 6;
  static const int memoryFull = 7;
  static const int storageError = 8;
  static const int fileNotFound = 9;
  static const int formatError = 10;
  static const int permissionDenied = 11;
  static const int deviceNotReady = 12;

  static String getMessage(int code) {
    switch (code) {
      case success:
        return 'Success';
      case unknownCommand:
        return 'Unknown command';
      case invalidParameter:
        return 'Invalid parameter';
      case operationFailed:
        return 'Operation failed';
      case busy:
        return 'Device is busy';
      case unsupported:
        return 'Unsupported operation';
      case timeout:
        return 'Operation timed out';
      case memoryFull:
        return 'Memory is full';
      case storageError:
        return 'Storage error';
      case fileNotFound:
        return 'File not found';
      case formatError:
        return 'Format error';
      case permissionDenied:
        return 'Permission denied';
      case deviceNotReady:
        return 'Device not ready';
      default:
        return 'Unknown device error';
    }
  }
}
