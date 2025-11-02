class HttpApi {
  /// Heartbeat check – returns success if device is alive
  static const String heartbeat = '?custom=1&cmd=3016';

  /// Query firmware version – format: xCam_0729_001
  static const String queryVersion = '?custom=1&cmd=3012';

  /// Get battery level
  static const String getBatteryLevel = '?custom=1&cmd=3019';

  /// Capture photo (only works in photo mode)
  static const String capture = '?custom=1&cmd=1001';

  /// Get number of photos that can still be taken
  static const String freeCaptureNum = '?custom=1&cmd=1003';

  /// Query current system status (returns all settings)
  static const String queryCurrentStatus = '?custom=1&cmd=3014';

  /// Change application mode (photo/movie/playback)
  /// NOTE: Incorrect mode may cause capture failure
  static const String appModeChange = '?custom=1&cmd=3001&par=';

  /// Set WiFi SSID (max 32 bytes, alphanumeric)
  static const String setSSID = '?custom=1&cmd=3003&str=';

  /// Set WiFi passphrase (max 26 bytes, alphanumeric)
  static const String setPassphrase = '?custom=1&cmd=3004&str=';

  /// RTSP live stream URL (used in movie mode)
  static const String rtsp = 'rtsp://192.168.1.254/xxx.mov';

  /// MJPG live stream URL (used in photo mode)
  static const String streamingUrl = 'http://192.168.1.254:8192';

  /// Get hardware capacity (returns component info)
  static const String getHardwareCapacity = '?custom=1&cmd=3022';

  /// Get available disk space (in bytes)
  static const String getDiskFreeSpace = '?custom=1&cmd=3017';

  /// Get list of files (only works in playback mode)
  static const String getFileList = '?custom=1&cmd=3015';

  /// Get thumbnail of a photo
  static const String getThumbnail = '?custom=1&cmd=4001';

  /// Get screennail (display image on phone)
  static const String getScreennail = '?custom=1&cmd=4002';

  /// Delete a specific file by path
  static const String deleteFile = '?custom=1&cmd=4003&str=';

  /// Get disk space (new command added on 2021/04/19)
  static const String getDiskSpace = '?custom=1&cmd=3039';

  /// Format storage – 0 for flash, 1 for SD card (only SD card is supported)
  static const String format = '?custom=1&cmd=3010&par=1';

  /// Reset all camera settings to default
  static const String systemReset = '?custom=1&cmd=3011';

  /// Enable/disable HDR (1 = on, 0 = off)
  static const String setHDR = '?custom=1&cmd=2004&par=';

  /// Set system date (format: yyyy-mm-dd)
  static const String setDate = '?custom=1&cmd=3005&str=';

  /// Set system time (format: hh:mm:ss)
  static const String setTime = '?custom=1&cmd=3006&str=';

  /// Set auto power-off time (0, 1min, 2min, etc.)
  static const String powerOff = '?custom=1&cmd=3007&par=';

  /// Enable/disable sound recording (0 = off, 1 = on)
  static const String setSoundRecording = '?custom=1&cmd=2007&par=';

  /// Save current menu settings to flash
  static const String saveMenuInfo = '?custom=1&cmd=3021';

  /// Get photo IQ information
  static const String getIQInfo = '?custom=1&cmd=3040';

  /// Enable/disable SHDR (Smart HDR) – 0 = off, 1 = on
  static const String setSHDR = '?custom=1&cmd=3041&par=';

  /// Enable/disable WDR (Wide Dynamic Range) – 0 = off, 1 = on
  /// NOTE: SHDR and WDR are mutually exclusive
  static const String setWDR = '?custom=1&cmd=3042&par=';

  /// Set photo exposure value (EV)
  /// Values range from EV_P20 to EV_N20
  static const String setEV = '?custom=1&cmd=3043&par=';

  /// Set photo sharpness (0–100)
  static const String setSharpness = '?custom=1&cmd=3044&par=';

  /// Set photo saturation (0–100)
  static const String setSaturation = '?custom=1&cmd=3045&par=';

  /// Set ISO level (AUTO, 100, 200, 400, 800, 1600)
  static const String setISO = '?custom=1&cmd=3046&par=';

  /// Download calibration map file
  static const String mapFile = 'http://192.168.1.254/Maps.zip';

  /// Get SSID and passphrase
  static const String getSSIDAndPassphrase = '?custom=1&cmd=3029';

  /// Trigger firmware update (requires prior upload)
  static const String firmwareUpdate = '?custom=1&cmd=3050';
}
