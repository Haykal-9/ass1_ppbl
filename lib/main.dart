import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Player Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const VideoPlayerDemo(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class VideoPlayerDemo extends StatefulWidget {
  const VideoPlayerDemo({super.key});

  @override
  State<VideoPlayerDemo> createState() => _VideoPlayerDemoState();
}

class _VideoPlayerDemoState extends State<VideoPlayerDemo> {
  // API 1: VideoPlayerController.networkUrl() — load video dari internet
  late VideoPlayerController _controller;

  bool _isInitialized = false;
  bool _isLoading = false;
  bool _showControls = true;
  bool _isLooping = false;
  double _currentVolume = 1.0;
  double _playbackSpeed = 1.0;
  Timer? _hideControlsTimer;
  String? _errorMessage;


  @override
  void initState() {
    super.initState();
    // API 1: VideoPlayerController.asset() — load video dari asset lokal
    _controller = VideoPlayerController.asset('assets/demo_video.mp4');
    _initializeVideo();
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _controller.dispose();

    super.dispose();
  }

  // API 2: controller.initialize() — siapkan video sebelum diputar
  Future<void> _initializeVideo() async {
    try {
      await _controller.initialize();
      // API 7: controller.setLooping()
      _controller.setLooping(_isLooping);
      _controller.setVolume(_currentVolume);
      _controller.setPlaybackSpeed(_playbackSpeed);
      setState(() {
        _isInitialized = true;
        _isLoading = false;
        _errorMessage = null;
      });
      _startHideTimer();
    } catch (e) {
      debugPrint('Video error: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat video: $e';
      });
    }
  }


  // Load ulang video asset lokal
  void _loadAssetVideo(String assetPath) {
    setState(() {
      _isInitialized = false;
      _isLoading = true;
      _errorMessage = null;
    });

    _hideControlsTimer?.cancel();
    _controller.dispose();

    _controller = VideoPlayerController.asset(assetPath);
    _initializeVideo();
  }

  void _startHideTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (_controller.value.isPlaying && mounted) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  // API 3: controller.play()
  void _playVideo() {
    _controller.play();
    _startHideTimer();
    setState(() {});
  }

  // API 4: controller.pause()
  void _pauseVideo() {
    _controller.pause();
    _hideControlsTimer?.cancel();
    setState(() => _showControls = true);
  }

  void _togglePlayPause() {
    _controller.value.isPlaying ? _pauseVideo() : _playVideo();
  }

  // API 5: controller.seekTo()
  void _seekTo(Duration position) {
    _controller.seekTo(position);
    _startHideTimer();
  }

  void _seekForward() {
    final cur = _controller.value.position;
    final dur = _controller.value.duration;
    final next = cur + const Duration(seconds: 10);
    _seekTo(next > dur ? dur : next);
  }

  void _seekBackward() {
    final cur = _controller.value.position;
    final next = cur - const Duration(seconds: 10);
    _seekTo(next < Duration.zero ? Duration.zero : next);
  }

  // API 6: controller.setVolume()
  void _setVolume(double volume) {
    _controller.setVolume(volume);
    setState(() => _currentVolume = volume);
  }

  // API 7: controller.setLooping()
  void _toggleLooping() {
    final newLoop = !_isLooping;
    _controller.setLooping(newLoop);
    setState(() => _isLooping = newLoop);
  }

  // API 8: controller.setPlaybackSpeed()
  void _setPlaybackSpeed(double speed) {
    _controller.setPlaybackSpeed(speed);
    setState(() => _playbackSpeed = speed);
    Navigator.pop(context);
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  // ── Speed bottom sheet ──
  void _showSpeedSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF212121),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          maxChildSize: 0.7,
          minChildSize: 0.3,
          expand: false,
          builder: (ctx, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Kecepatan Putar',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const Divider(color: Colors.white12),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0].map((sp) {
                        final sel = _playbackSpeed == sp;
                        return ListTile(
                          leading: sel
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : const SizedBox(width: 20),
                          title: Text(
                            sp == 1.0 ? 'Normal' : '${sp}x',
                            style: TextStyle(
                                color: sel ? Colors.white : Colors.white70,
                                fontWeight: sel ? FontWeight.w600 : FontWeight.normal),
                          ),
                          onTap: () => _setPlaybackSpeed(sp),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── Settings bottom sheet ──
  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF212121),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Speed
                  ListTile(
                    leading: const Icon(Icons.speed,
                        color: Colors.white70, size: 22),
                    title: const Text('Kecepatan Putar',
                        style: TextStyle(color: Colors.white)),
                    trailing: Text(
                      _playbackSpeed == 1.0 ? 'Normal' : '${_playbackSpeed}x',
                      style: const TextStyle(color: Colors.white54),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showSpeedSheet();
                    },
                  ),
                  // Loop
                  ListTile(
                    leading: Icon(
                      _isLooping ? Icons.repeat_one : Icons.repeat,
                      color: _isLooping ? Colors.red : Colors.white70,
                      size: 22,
                    ),
                    title: const Text('Loop Video',
                        style: TextStyle(color: Colors.white)),
                    trailing: Switch(
                      value: _isLooping,
                      activeThumbColor: Colors.red,
                      onChanged: (_) {
                        _toggleLooping();
                        setSheetState(() {});
                      },
                    ),
                    onTap: () {
                      _toggleLooping();
                      setSheetState(() {});
                    },
                  ),
                  // Volume
                  ListTile(
                    leading: Icon(
                      _currentVolume == 0
                          ? Icons.volume_off
                          : Icons.volume_up,
                      color: Colors.white70,
                      size: 22,
                    ),
                    title: const Text('Volume',
                        style: TextStyle(color: Colors.white)),
                    subtitle: SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: Colors.red,
                        inactiveTrackColor: Colors.white24,
                        thumbColor: Colors.red,
                        overlayColor: Colors.red.withAlpha(40),
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6),
                      ),
                      child: Slider(
                        value: _currentVolume,
                        min: 0.0,
                        max: 1.0,
                        onChanged: (v) {
                          _setVolume(v);
                          setSheetState(() {});
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════
  //  VIDEO PLAYER + OVERLAY CONTROLS
  // ═══════════════════════════════════════════════════
  Widget _buildPlayer() {
    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        color: Colors.black,
        child: _isInitialized
            ? Stack(
                alignment: Alignment.center,
                children: [
                  // API 9: VideoPlayer(controller)
                  Center(
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                  if (_showControls) _buildOverlay(),
                ],
              )
            : Center(
                child: _errorMessage != null
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.red, size: 48),
                          const SizedBox(height: 12),
                          Text(_errorMessage!,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ],
                      )
                    : const CircularProgressIndicator(
                        color: Colors.red, strokeWidth: 3),
              ),
      ),
    );
  }

  Widget _buildOverlay() {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        return AnimatedOpacity(
          opacity: _showControls ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 250),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black54,
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black87,
                ],
                stops: [0.0, 0.25, 0.65, 1.0],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ── Top row: settings ──
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.settings,
                            color: Colors.white, size: 22),
                        onPressed: _showSettingsSheet,
                      ),
                    ],
                  ),
                ),
                // ── Center: play controls ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.replay_10,
                          color: Colors.white, size: 36),
                      onPressed: _seekBackward,
                    ),
                    const SizedBox(width: 24),
                    GestureDetector(
                      onTap: _togglePlayPause,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white24, width: 1),
                        ),
                        child: Icon(
                          value.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      icon: const Icon(Icons.forward_10,
                          color: Colors.white, size: 36),
                      onPressed: _seekForward,
                    ),
                  ],
                ),
                // ── Bottom: progress bar ──
                _buildProgressBar(value),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(VideoPlayerValue value) {
    final pos = value.position;
    final dur = value.duration;
    final progress = dur.inMilliseconds > 0
        ? pos.inMilliseconds / dur.inMilliseconds
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8, bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // API 10: seekable progress slider (replaces VideoProgressIndicator)
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Colors.red,
              inactiveTrackColor: Colors.white30,
              thumbColor: Colors.red,
              overlayColor: Colors.red.withAlpha(40),
              trackHeight: 3,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: (v) {
                _seekTo(Duration(
                    milliseconds: (v * dur.inMilliseconds).toInt()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_formatDuration(pos)} / ${_formatDuration(dur)}',
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                if (_playbackSpeed != 1.0)
                  Text('${_playbackSpeed}x',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  //  VIDEO DEMO BUTTONS
  // ═══════════════════════════════════════════════════
  Widget _buildDemoVideos() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.video_library, color: Colors.deepPurple.shade700, size: 18),
              const SizedBox(width: 8),
              const Text('Video Demo',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _loadAssetVideo('assets/demo_video.mp4'),
                  icon: const Icon(Icons.video_library, size: 16),
                  label: const Text('Video 1', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.deepPurple,
                    side: BorderSide(color: Colors.deepPurple.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _loadAssetVideo('assets/demo_video2.mp4'),
                  icon: const Icon(Icons.video_library, size: 16),
                  label: const Text('Video 2', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.deepPurple,
                    side: BorderSide(color: Colors.deepPurple.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  // ═══════════════════════════════════════════════════
  //  API SUMMARY CARD
  // ═══════════════════════════════════════════════════
  Widget _buildApiSummary() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.code, color: Colors.deepPurple.shade700, size: 18),
              const SizedBox(width: 8),
              const Text('Ringkasan 10 API yang Dipakai',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          _apiRow('1', 'VideoPlayerController.networkUrl()'),
          _apiRow('2', 'controller.initialize()'),
          _apiRow('3', 'controller.play()'),
          _apiRow('4', 'controller.pause()'),
          _apiRow('5', 'controller.seekTo(Duration)'),
          _apiRow('6', 'controller.setVolume(double)'),
          _apiRow('7', 'controller.setLooping(bool)'),
          _apiRow('8', 'controller.setPlaybackSpeed(double)'),
          _apiRow('9', 'VideoPlayer(controller)'),
          _apiRow('10', 'VideoProgressIndicator(controller)'),
        ],
      ),
    );
  }

  Widget _apiRow(String num, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: Colors.deepPurple.withAlpha(30),
            child: Text(num,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade700)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Player Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Video player (fixed 16:9 at top)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _buildPlayer(),
          ),
          // Scrollable content below
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildDemoVideos(),
                  _buildApiSummary(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}