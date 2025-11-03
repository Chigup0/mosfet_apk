import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mosfet2/http/model.dart';
import 'package:mosfet2/services/file_service.dart';
import 'package:mosfet2/services/screennail_service.dart';
import 'package:mosfet2/pages/file_viewer_page.dart';

class FilesPage extends StatefulWidget {
  const FilesPage({super.key});

  @override
  State<FilesPage> createState() => _FilesPageState();
}

class _FilesPageState extends State<FilesPage> {
  late final Dio _dio;
  late final ScreennailService _screennailService;
  List<CameraFile> files = [];
  List<CameraFile> filteredFiles = [];
  bool isLoading = false;
  String filterType = 'all'; // 'all', 'photos', 'videos'
  String viewMode = 'list'; // 'list' or 'grid'
  Map<String, dynamic> thumbnailCache = {}; // Cache for loaded thumbnails

  @override
  void initState() {
    super.initState();
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    _screennailService = ScreennailService(dio: _dio);
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => isLoading = true);
    try {
      final fileService = FileService(dio: _dio);
      final response = await fileService.getFileList();

      if (response != null) {
        setState(() {
          files = response.files;
          _applyFilter();
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load file list')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading files: $e')));
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _applyFilter() {
    switch (filterType) {
      case 'photos':
        filteredFiles = files.where((f) => f.isPhoto).toList();
        break;
      case 'videos':
        filteredFiles = files.where((f) => f.isVideo).toList();
        break;
      default:
        filteredFiles = files;
    }
    // Sort by time (newest first)
    filteredFiles.sort((a, b) => b.timecode.compareTo(a.timecode));
  }

  void _changeFilter(String newFilter) {
    setState(() {
      filterType = newFilter;
      _applyFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Files'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                viewMode = viewMode == 'list' ? 'grid' : 'list';
              });
            },
            icon: Icon(viewMode == 'list' ? Icons.grid_view : Icons.list),
            tooltip: 'Toggle view mode',
          ),
          IconButton(onPressed: _loadFiles, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          // Filter tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  _buildFilterButton('All', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterButton('Photos', 'photos'),
                  const SizedBox(width: 8),
                  _buildFilterButton('Videos', 'videos'),
                ],
              ),
            ),
          ),
          // File count
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredFiles.length} files',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (files.isNotEmpty)
                  Text(
                    'Total: ${_formatTotalSize()}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
              ],
            ),
          ),
          // File list
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredFiles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          filterType == 'all'
                              ? 'No files found'
                              : 'No ${filterType == 'photos' ? 'photos' : 'videos'} found',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : viewMode == 'list'
                ? ListView.builder(
                    itemCount: filteredFiles.length,
                    itemBuilder: (context, index) {
                      final file = filteredFiles[index];
                      return _buildFileItem(file);
                    },
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 0.85,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemCount: filteredFiles.length,
                    itemBuilder: (context, index) {
                      final file = filteredFiles[index];
                      return _buildFileGridItem(file);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String type) {
    final isSelected = filterType == type;
    return ElevatedButton(
      onPressed: () => _changeFilter(type),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : Colors.grey[300],
        foregroundColor: isSelected
            ? Colors.white
            : Theme.of(context).colorScheme.primary,
      ),
      child: Text(label),
    );
  }

  Widget _buildFileItem(CameraFile file) {
    final icon = file.isVideo ? Icons.videocam : Icons.image;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 32,
        ),
        title: Text(
          file.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              file.time,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            Text(
              file.formattedSize,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        onTap: () => _openFileViewer(file),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Text('View Details'),
              onTap: () => _showFileDetails(file),
            ),
            PopupMenuItem(
              child: const Text('Copy Path'),
              onTap: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Path: ${file.path}')));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileGridItem(CameraFile file) {
    final icon = file.isVideo ? Icons.videocam : Icons.image;
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () => _openFileViewer(file),
        onLongPress: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Path: ${file.path}')));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail area
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.grey[300],
                child: FutureBuilder<ScreennailResponse?>(
                  future: _screennailService.getScreennail(file.path),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasData &&
                        snapshot.data != null &&
                        snapshot.data!.isSuccess &&
                        snapshot.data!.imageData != null) {
                      return Image.memory(
                        snapshot.data!.imageData!,
                        fit: BoxFit.cover,
                      );
                    }

                    // Fallback to icon if no thumbnail
                    return Center(
                      child: Icon(
                        icon,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    );
                  },
                ),
              ),
            ),
            // File info
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    file.formattedSize,
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openFileViewer(CameraFile file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FileViewerPage(file: file),
      ),
    );
  }

  void _showFileDetails(CameraFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('File Name:', file.name),
              _buildDetailRow('Path:', file.path),
              _buildDetailRow('Size:', file.formattedSize),
              _buildDetailRow('Date/Time:', file.time),
              _buildDetailRow('Timecode:', file.timecode.toString()),
              _buildDetailRow(
                'Attributes:',
                '0x${file.attr.toRadixString(16)}',
              ),
              _buildDetailRow(
                'Type:',
                file.isVideo
                    ? 'Video'
                    : file.isPhoto
                    ? 'Photo'
                    : 'File',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }

  String _formatTotalSize() {
    int totalSize = files.fold(0, (sum, file) => sum + file.size);
    if (totalSize < 1024) return '$totalSize B';
    if (totalSize < 1024 * 1024)
      return '${(totalSize / 1024).toStringAsFixed(2)} KB';
    if (totalSize < 1024 * 1024 * 1024) {
      return '${(totalSize / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(totalSize / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
