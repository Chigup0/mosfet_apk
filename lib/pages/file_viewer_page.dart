import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mosfet2/http/model.dart';

class FileViewerPage extends StatefulWidget {
  final CameraFile file;
  final String baseUrl;

  const FileViewerPage({
    super.key,
    required this.file,
    this.baseUrl = 'http://192.168.1.254/',
  });

  @override
  State<FileViewerPage> createState() => _FileViewerPageState();
}

class _FileViewerPageState extends State<FileViewerPage> {
  late final player = Player();
  late final VideoController controller;

  @override
  void initState() {
    super.initState();
    controller = VideoController(player);
    _loadMedia();
  }

  void _loadMedia() {
    // Convert file path to streaming URL
    // Input: A:\NOVATEK\MOVIE\20251102232149_000001A
    // Output: http://192.168.1.254/NOVATEK/MOVIE/20251102232149_000001A
    String urlPath = widget.file.path
        .replaceFirst('A:\\', '')
        .replaceAll('\\', '/');

    final mediaUrl = '${widget.baseUrl}$urlPath';

    player.open(Media(mediaUrl));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.file.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Media Player
          Expanded(
            child: widget.file.isVideo
                ? Video(controller: controller)
                : _buildImageViewer(),
          ),
          // File Information
          Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'File: ${widget.file.name}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Size: ${widget.file.formattedSize}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Time: ${widget.file.time}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  'Path: ${widget.file.path}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build image viewer for photo files
  Widget _buildImageViewer() {
    String urlPath = widget.file.path
        .replaceFirst('A:\\', '')
        .replaceAll('\\', '/');
    final imageUrl = '${widget.baseUrl}$urlPath';

    return Container(
      color: Colors.black,
      child: Center(
        child: Image.network(
          imageUrl,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.broken_image, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Failed to load image',
                  style: TextStyle(color: Colors.red[400]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
