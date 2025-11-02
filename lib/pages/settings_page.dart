import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mosfet2/http/api.dart';
import 'package:mosfet2/services/system_reset_service.dart';

import '../services/datetime_service.dart';
import '../services/firmware_service.dart';
import '../services/format_service.dart';
import '../services/wifi_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Dio _dio;

  // Settings data
  String wifiName = 'Loading...';
  String password = '****';
  String firmwareVersion = 'Loading...';
  String videoResolution = 'Loading...';
  bool soundRecording = true;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => isLoading = true);
    try {
      // Load WiFi settings
      await _loadWifiSettings();
      // Load firmware version
      await _loadFirmwareVersion();
      // Load video resolution
      await _loadVideoResolution();

      setState(() => isLoading = false);
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading settings: $e')));
      }
    }
  }

  Future<void> _loadWifiSettings() async {
    try {
      final wifiService = WiFiService(dio: _dio);
      final response = await wifiService.getWiFiSettings();

      if (response != null && response.isSuccess) {
        setState(() {
          wifiName = response.ssid ?? 'Unknown';
          password = '••••••••'; // Keep password masked
        });
      } else {
        setState(() {
          wifiName = 'Unable to load';
          password = '••••••••';
        });
      }
    } catch (e) {
      print('Error loading WiFi settings: $e');
    }
  }

  Future<void> _loadFirmwareVersion() async {
    try {
      final firmwareService = FirmwareService(dio: _dio);
      final response = await firmwareService.getFirmwareVersion();

      if (response != null && response.isSuccess) {
        setState(() => firmwareVersion = response.version ?? 'Unknown');
      } else {
        setState(() => firmwareVersion = 'Unable to load');
      }
    } catch (e) {
      print('Error loading firmware: $e');
      setState(() => firmwareVersion = 'Error');
    }
  }

  Future<void> _loadVideoResolution() async {
    try {
      final response = await _dio.get(
        'http://192.168.1.254/?custom=1&cmd=2010',
      );
      if (response.statusCode == 200) {
        setState(() => videoResolution = '1080p');
      }
    } catch (e) {
      print('Error loading resolution: $e');
    }
  }

  Future<void> _formatSDCard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Format SD Card'),
        content: const Text('Are you sure? This will delete all data.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Format'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final formatService = FormatService(dio: _dio);
        final response = await formatService.formatCardStorage();

        if (mounted) {
          if (response != null && response.isFormatting) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('SD Card formatted successfully')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('SD Card format failed')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error formatting SD Card: $e')),
          );
        }
      }
    }
  }

  Future<void> _toggleSoundRecording(bool value) async {
    try {
      await _dio.get(
        'http://192.168.1.254/${HttpApi.setSoundRecording}${value ? 1 : 0}',
      );
      setState(() => soundRecording = value);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sound recording ${value ? 'enabled' : 'disabled'}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _syncDateTime() async {
    try {
      final dateTimeService = DateTimeService(dio: _dio);
      final (dateSuccess, timeSuccess) = await dateTimeService.syncDateTime();

      if (mounted) {
        final message = dateSuccess && timeSuccess
            ? 'Date and time synced successfully'
            : dateSuccess
            ? 'Date synced, but time sync failed'
            : timeSuccess
            ? 'Time synced, but date sync failed'
            : 'Failed to sync date and time';

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error syncing date/time: $e')));
      }
    }
  }

  Future<void> _resetSystem() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset System'),
        content: const Text(
          'Are you sure? This will reset all settings to their default values.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final systemResetService = SystemResetService(dio: _dio);
        final response = await systemResetService.resetSystem();

        if (mounted) {
          if (response != null && response.isResetSuccessful) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'System reset successfully. Please restart the camera.',
                ),
              ),
            );
            // Reload settings after reset
            Future.delayed(const Duration(seconds: 2), _loadSettings);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('System reset failed')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error resetting system: $e')));
        }
      }
    }
  }

  Future<void> _editWiFiSettings() async {
    final ssidController = TextEditingController(text: wifiName);
    final passphraseController = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit WiFi Settings'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ssidController,
                maxLength: 32,
                decoration: const InputDecoration(
                  labelText: 'WiFi SSID (max 32 chars)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passphraseController,
                maxLength: 26,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'WiFi Passphrase (max 26 chars)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, {
              'ssid': ssidController.text,
              'passphrase': passphraseController.text,
            }),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _setWiFiSettings(result['ssid']!, result['passphrase']!);
    }
  }

  Future<void> _setWiFiSettings(String ssid, String passphrase) async {
    try {
      final wifiService = WiFiService(dio: _dio);

      // Set WiFi settings via service
      final (ssidResult, passphraseResult) = await wifiService.setWiFiSettings(
        ssid,
        passphrase,
      );

      if (mounted) {
        if (ssidResult.isSuccess && passphraseResult.isSuccess) {
          setState(() {
            wifiName = ssid;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'WiFi settings updated. Please reconnect WiFi on your device.',
              ),
            ),
          );
        } else {
          final errorMsg = !ssidResult.isSuccess
              ? 'SSID: ${ssidResult.message}'
              : 'Passphrase: ${passphraseResult.message}';

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $errorMsg')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating WiFi settings: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // WiFi Settings Section
                  _buildSectionHeader('WiFi Settings'),
                  _buildSettingTile('WiFi Name (SSID)', wifiName, Icons.wifi),
                  _buildSettingTile('Password', '••••••••', Icons.lock),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _editWiFiSettings,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit WiFi Settings'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Device Info Section
                  _buildSectionHeader('Device Information'),
                  _buildSettingTile(
                    'Firmware Version',
                    firmwareVersion,
                    Icons.info,
                  ),
                  const SizedBox(height: 24),

                  // Date & Time Sync Section
                  _buildSectionHeader('Date & Time Synchronization'),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _syncDateTime,
                      icon: const Icon(Icons.schedule),
                      label: const Text('Sync Device Date & Time'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Synchronize camera date and time with your device',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),

                  // Video Settings Section
                  _buildSectionHeader('Video Settings'),
                  _buildSettingTile(
                    'Video Resolution',
                    videoResolution,
                    Icons.videocam,
                  ),
                  const SizedBox(height: 16),

                  // Sound Recording Toggle
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.mic,
                                color: Theme.of(context).colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Sound Recording',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    soundRecording ? 'Enabled' : 'Disabled',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Switch(
                            value: soundRecording,
                            onChanged: _toggleSoundRecording,
                            activeColor: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Storage Section
                  _buildSectionHeader('Storage'),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _formatSDCard,
                      icon: const Icon(Icons.delete),
                      label: const Text('Format SD Card'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Warning: This will delete all data on the SD card',
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                  const SizedBox(height: 24),

                  // System Reset Section
                  _buildSectionHeader('System Management'),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _resetSystem,
                      icon: const Icon(Icons.settings_backup_restore),
                      label: const Text('Reset System Settings'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Warning: This will reset all settings to default values',
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                  const SizedBox(height: 24),

                  // Refresh Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _loadSettings,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh Settings'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildSettingTile(String title, String value, IconData icon) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
