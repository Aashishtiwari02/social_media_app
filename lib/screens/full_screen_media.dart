import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class FullScreenMedia extends StatefulWidget {
  final String mediaPath;
  final bool isVideo;

  const FullScreenMedia({
    Key? key,
    required this.mediaPath,
    this.isVideo =
        false, // defaults to false, but we can detect internally too if preferred
  }) : super(key: key);

  @override
  _FullScreenMediaState createState() => _FullScreenMediaState();
}

class _FullScreenMediaState extends State<FullScreenMedia> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo) {
      _controller = VideoPlayerController.file(File(widget.mediaPath))
        ..initialize().then((_) {
          if (mounted) {
            setState(() {
              _initialized = true;
            });
            _controller!.play();
          }
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: widget.isVideo ? _buildVideoPlayer() : _buildImageView(),
      ),
    );
  }

  Widget _buildImageView() {
    return InteractiveViewer(
      child: Image.file(
        File(widget.mediaPath),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (!_initialized || _controller == null) {
      return const CircularProgressIndicator(color: Colors.white);
    }

    return AspectRatio(
      aspectRatio: _controller!.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(_controller!),
          GestureDetector(
            onTap: () {
              setState(() {
                _controller!.value.isPlaying
                    ? _controller!.pause()
                    : _controller!.play();
              });
            },
            child: Container(
              color: Colors.transparent,
              child: Center(
                child: _controller!.value.isPlaying
                    ? const SizedBox.shrink()
                    : const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 50,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
