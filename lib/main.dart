import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:status_saver_pro/splash_screen.dart';
import 'package:video_player/video_player.dart';
import 'package:gal/gal.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StatusSaverApp());
}

class StatusSaverApp extends StatelessWidget {
  const StatusSaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Status Saver Pro',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF075E54),
        scaffoldBackgroundColor: const Color(0xFF121B22),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F2C34),
          elevation: 5,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF25D366),
          brightness: Brightness.dark,
        ),
      ),
      home: const SplashScreen(),
            // const StatusHomePage(),
    );
  }
}

class StatusHomePage extends StatefulWidget {
  const StatusHomePage({super.key});

  @override
  State<StatusHomePage> createState() => _StatusHomePageState();
}

class _StatusHomePageState extends State<StatusHomePage> {
  List<FileSystemEntity> _images = [];
  List<FileSystemEntity> _videos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndFetch();
  }

  Future<void> _checkPermissionsAndFetch() async {
    setState(() => _isLoading = true);
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    
    bool isPermissionGranted = false;
    if (androidInfo.version.sdkInt >= 30) {
      isPermissionGranted = await Permission.manageExternalStorage.request().isGranted;
    } else {
      isPermissionGranted = await Permission.storage.request().isGranted;
    }

    if (isPermissionGranted) {
      _fetchFiles();
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _fetchFiles() {
    final List<String> paths = [
      '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/.Statuses',
      '/storage/emulated/0/Android/media/com.whatsapp.w4b/WhatsApp Business/Media/.Statuses',
    ];

    List<FileSystemEntity> allFiles = [];
    for (String path in paths) {
      final dir = Directory(path);
      if (dir.existsSync()) {
        allFiles.addAll(dir.listSync());
      }
    }

    setState(() {
      _images = allFiles.where((f) => f.path.endsWith('.jpg') || f.path.endsWith('.png')).toList();
      _videos = allFiles.where((f) => f.path.endsWith('.mp4')).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Status Saver Pro"),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _checkPermissionsAndFetch),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFF25D366),
            labelColor: Color(0xFF25D366),
            tabs: [
              Tab(icon: Icon(Icons.image), text: "Photos"),
              Tab(icon: Icon(Icons.videocam), text: "Videos"),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF25D366)))
            : TabBarView(
                children: [
                  StatusGrid(files: _images, isVideo: false, onRefresh: _fetchFiles),
                  StatusGrid(files: _videos, isVideo: true, onRefresh: _fetchFiles),
                ],
              ),
      ),
    );
  }
}

class StatusGrid extends StatelessWidget {
  final List<FileSystemEntity> files;
  final bool isVideo;
  final VoidCallback onRefresh;

  const StatusGrid({super.key, required this.files, required this.isVideo, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) return const Center(child: Text("No statuses found."));

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.8,
      ),
      itemCount: files.length,
      itemBuilder: (context, index) => StatusCard(file: files[index], isVideo: isVideo, onRefresh: onRefresh),
    );
  }
}

class StatusCard extends StatelessWidget {
  final FileSystemEntity file;
  final bool isVideo;
  final VoidCallback onRefresh;

  const StatusCard({super.key, required this.file, required this.isVideo, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PreviewScreen(file: File(file.path), isVideo: isVideo))),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: const Color(0xFF1F2C34)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // THUMBNAIL LOGIC
              isVideo 
                ? VideoThumbnailWidget(videoPath: file.path)
                : Image.file(File(file.path), fit: BoxFit.cover),
              
              if (isVideo) const Center(child: Icon(Icons.play_circle_outline, size: 40, color: Colors.white70)),

              // DELETE
              Positioned(
                top: 5,
                left: 5,
                child: GestureDetector(
                  onTap: () async {
                    await file.delete();
                    onRefresh();
                  },
                  child: const CircleAvatar(backgroundColor: Colors.black54, radius: 15, child: Icon(Icons.delete, size: 16, color: Colors.red)),
                ),
              ),

              // DOWNLOAD
              Positioned(
                bottom: 8,
                right: 8,
                child: FloatingActionButton.small(
                  heroTag: "btn_${file.path}",
                  backgroundColor: const Color(0xFF25D366),
                  onPressed: () async {
                    if (isVideo) {
                      await Gal.putVideo(file.path);
                    } else {
                      await Gal.putImage(file.path);
                    }
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saved to Gallery!")));
                  },
                  child: const Icon(Icons.download, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// NEW WIDGET FOR VIDEO THUMBNAILS
class VideoThumbnailWidget extends StatelessWidget {
  final String videoPath;
  const VideoThumbnailWidget({super.key, required this.videoPath});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 250,
        quality: 25,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          return Image.memory(snapshot.data!, fit: BoxFit.cover);
        }
        return Container(color: Colors.black26, child: const Center(child: CircularProgressIndicator(strokeWidth: 2)));
      },
    );
  }
}

class PreviewScreen extends StatefulWidget {
  final File file;
  final bool isVideo;
  const PreviewScreen({super.key, required this.file, required this.isVideo});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo) {
      _controller = VideoPlayerController.file(widget.file)..initialize().then((_) {
        setState(() {});
        _controller!.play();
      });
    }
  }

  @override
  void dispose() { _controller?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => Share.shareXFiles([XFile(widget.file.path)]),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              if (widget.isVideo) {
                await Gal.putVideo(widget.file.path);
              } else {
                await Gal.putImage(widget.file.path);
              }
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saved to Gallery!")));
            },
          ),
        ],
      ),
      body: Center(
        child: widget.isVideo
          ? (_controller != null && _controller!.value.isInitialized 
              ? AspectRatio(aspectRatio: _controller!.value.aspectRatio, child: VideoPlayer(_controller!)) 
              : const CircularProgressIndicator())
          : InteractiveViewer(child: Image.file(widget.file)),
      ),
    );
  }
}