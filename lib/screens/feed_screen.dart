import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import '../models/post_model.dart' as model;
import '../services/storage_service.dart';
import 'create_post_screen.dart';

class FeedScreen extends StatefulWidget {
  final StorageService storageService;

  const FeedScreen({Key? key, required this.storageService}) : super(key: key);

  @override
  _FeedScreenState createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<model.Post> _posts = [];

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final posts = widget.storageService.getPosts();
    // Sort by newest
    posts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    setState(() {
      _posts = posts;
    });
  }

  Future<void> _navigateToCreatePost() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CreatePostScreen(storageService: widget.storageService),
      ),
    );

    if (result == true) {
      _loadPosts();
    }
  }

  Future<void> _toggleLike(model.Post post) async {
    setState(() {
      post.isLiked = !post.isLiked;
      post.likeCount += post.isLiked ? 1 : -1;
    });
    await post.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Home'), centerTitle: true),

      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreatePost,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadPosts();
        },
        child: ListView.separated(
          padding: const EdgeInsets.only(top: 8, bottom: 20),
          itemCount: _posts.isEmpty ? 1 : _posts.length,
          separatorBuilder: (context, index) => const SizedBox(height: 24),
          itemBuilder: (context, index) {
            if (_posts.isEmpty) {
              return SizedBox(
                height: 300,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No posts yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      TextButton(
                        onPressed: _navigateToCreatePost,
                        child: const Text('Share your first photo'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return _PostItem(
              post: _posts[index],
              onLike: () => _toggleLike(_posts[index]),
            );
          },
        ),
      ),
    );
  }
}

class _PostItem extends StatelessWidget {
  final model.Post post;
  final VoidCallback onLike;

  const _PostItem({Key? key, required this.post, required this.onLike})
    : super(key: key);

  String _formatTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} mins ago';
    if (difference.inHours < 24) return '${difference.inHours} hours ago';
    return DateFormat('MMM d').format(timestamp);
  }

  String _getVisibilityText(model.Visibility vis) {
    switch (vis) {
      case model.Visibility.public:
        return 'Public';
      case model.Visibility.friends:
        return 'Friends';
      case model.Visibility.onlyMe:
        return 'Only Me';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'User', // Generic username
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_getVisibilityText(post.visibility)} • ${_formatTimeAgo(post.timestamp)}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),
        ),

        // Media
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _PostMedia(mediaPaths: post.mediaPaths),
        ),

        // Actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              GestureDetector(
                onTap: onLike,
                child: Icon(
                  Icons.favorite,
                  color: post.isLiked
                      ? Theme.of(context).primaryColor
                      : Colors.grey[600],
                  size: 28,
                ),
              ),
              const SizedBox(width: 20),
              Icon(
                Icons.chat_bubble_outline,
                color: Colors.grey[600],
                size: 26,
              ),
              const SizedBox(width: 20),
              Icon(Icons.share, color: Colors.grey[600], size: 26),
            ],
          ),
        ),

        // Likes Count
        if (post.likeCount > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              '${post.likeCount} likes',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),

        // Caption
        if (post.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black, fontSize: 14),
                children: [
                  const TextSpan(
                    text: 'User ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: post.text),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PostMedia extends StatefulWidget {
  final List<String> mediaPaths;

  const _PostMedia({Key? key, required this.mediaPaths}) : super(key: key);

  @override
  _PostMediaState createState() => _PostMediaState();
}

class _PostMediaState extends State<_PostMedia> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.mediaPaths.isEmpty) return const SizedBox.shrink();

    // Single Media
    if (widget.mediaPaths.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: _buildItem(widget.mediaPaths[0]),
        ),
      );
    }

    // Multiple Media Slider
    return Column(
      children: [
        SizedBox(
          height: 300, // Fixed height or aspect ratio based
          child: PageView.builder(
            itemCount: widget.mediaPaths.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _buildItem(widget.mediaPaths[index]),
                ),
              );
            },
          ),
        ),
        if (widget.mediaPaths.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.mediaPaths.length, (index) {
                return Container(
                  width: 8.0,
                  height: 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Colors.grey.withOpacity(0.5),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildItem(String path) {
    if (path.isEmpty) return const SizedBox.shrink();

    final lowerPath = path.toLowerCase();
    final isVideo =
        lowerPath.endsWith('.mp4') ||
        lowerPath.endsWith('.mov') ||
        lowerPath.endsWith('.avi') ||
        lowerPath.endsWith('.wmv');

    if (isVideo) {
      return _VideoItem(path: path);
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.broken_image, color: Colors.grey),
          ),
        );
      },
    );
  }
}

class _VideoItem extends StatefulWidget {
  final String path;

  const _VideoItem({Key? key, required this.path}) : super(key: key);

  @override
  _VideoItemState createState() => _VideoItemState();
}

class _VideoItemState extends State<_VideoItem> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _tryInitialize();
  }

  Future<void> _tryInitialize() async {
    try {
      _controller = VideoPlayerController.file(File(widget.path));
      await _controller.initialize();
      // Ensure the first frame is shown after the video is initialized
      if (mounted) {
        setState(() {
          _initialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('Error initializing video: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    if (_initialized) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Icon(Icons.error_outline, color: Colors.white),
        ),
      );
    }

    if (!_initialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _controller.value.isPlaying
              ? _controller.pause()
              : _controller.play();
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          ),
          if (!_controller.value.isPlaying)
            Container(
              decoration: const BoxDecoration(
                color: Colors.black45,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 50,
              ),
            ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _formatDuration(_controller.value.duration),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
