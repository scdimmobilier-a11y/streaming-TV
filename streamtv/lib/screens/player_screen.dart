import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/channel.dart';

/// Lecteur basé sur video_player → ExoPlayer/AndroidX Media3 sur Android.
class PlayerScreen extends StatefulWidget {
  final List<Channel> playlist;
  final int index;
  const PlayerScreen({super.key, required this.playlist, required this.index});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? _ctrl;
  late int _index = widget.index;
  bool _showUi = true;
  String? _error;
  Timer? _hideTimer;
  BoxFit _fit = BoxFit.contain;

  Channel get _ch => widget.playlist[_index];

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _play();
  }

  Future<void> _play() async {
    final old = _ctrl;
    setState(() { _ctrl = null; _error = null; });
    await old?.dispose();
    final uri = Uri.parse(_ch.url);
    final c = VideoPlayerController.networkUrl(uri,
        httpHeaders: _ch.headers,
        formatHint: _ch.url.contains('.m3u8') ? VideoFormat.hls : null,
        videoPlayerOptions: VideoPlayerOptions(allowBackgroundPlayback: false));
    try {
      await c.initialize().timeout(const Duration(seconds: 25));
      if (!mounted) { c.dispose(); return; }
      c.addListener(() {
        if (c.value.hasError && mounted && _error == null) {
          setState(() => _error = 'Flux interrompu');
        }
      });
      await c.play();
      setState(() => _ctrl = c);
      _scheduleHide();
    } catch (e) {
      await c.dispose();
      if (mounted) setState(() => _error = 'Chaîne indisponible ou géo-restreinte.');
    }
  }

  void _zap(int delta) {
    _index = (_index + delta) % widget.playlist.length;
    if (_index < 0) _index += widget.playlist.length;
    _play();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showUi = false);
    });
  }

  void _toggleUi() {
    setState(() => _showUi = !_showUi);
    if (_showUi) _scheduleHide();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _ctrl?.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleUi,
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() > 300) _zap(v < 0 ? 1 : -1);
        },
        child: Stack(fit: StackFit.expand, children: [
          if (c != null && c.value.isInitialized)
            FittedBox(
              fit: _fit,
              child: SizedBox(
                width: c.value.size.width, height: c.value.size.height,
                child: VideoPlayer(c)),
            )
          else if (_error != null)
            Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.white70),
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              Row(mainAxisSize: MainAxisSize.min, children: [
                FilledButton(onPressed: _play, child: const Text('Réessayer')),
                const SizedBox(width: 12),
                OutlinedButton(onPressed: () => _zap(1), child: const Text('Chaîne suivante')),
              ]),
            ]))
          else
            const Center(child: CircularProgressIndicator()),
          if (c != null && c.value.isBuffering)
            const Center(child: CircularProgressIndicator()),
          AnimatedOpacity(
            opacity: _showUi ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(ignoring: !_showUi, child: _overlay(c)),
          ),
        ]),
      ),
    );
  }

  Widget _overlay(VideoPlayerController? c) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.black87, Colors.transparent, Colors.transparent, Colors.black87])),
      child: SafeArea(child: Column(children: [
        Row(children: [
          const BackButton(color: Colors.white),
          Expanded(child: Text(_ch.name, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
            child: const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ]),
        const Spacer(),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(iconSize: 40, color: Colors.white,
              icon: const Icon(Icons.skip_previous), onPressed: () => _zap(-1)),
          IconButton(iconSize: 56, color: Colors.white,
              icon: Icon(c?.value.isPlaying == true ? Icons.pause_circle : Icons.play_circle),
              onPressed: c == null ? null : () {
                setState(() => c.value.isPlaying ? c.pause() : c.play());
                _scheduleHide();
              }),
          IconButton(iconSize: 40, color: Colors.white,
              icon: const Icon(Icons.skip_next), onPressed: () => _zap(1)),
        ]),
        const Spacer(),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          IconButton(color: Colors.white,
              icon: Icon(_fit == BoxFit.contain ? Icons.fit_screen : Icons.crop_free),
              onPressed: () => setState(() =>
                  _fit = _fit == BoxFit.contain ? BoxFit.cover : BoxFit.contain)),
          IconButton(color: Colors.white, icon: const Icon(Icons.screen_rotation),
              onPressed: () {
                final o = MediaQuery.of(context).orientation;
                SystemChrome.setPreferredOrientations(o == Orientation.portrait
                    ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
                    : [DeviceOrientation.portraitUp]);
              }),
        ]),
      ])),
    );
  }
}
