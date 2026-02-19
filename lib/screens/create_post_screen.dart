import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:uuid/uuid.dart';
import '../models/post_model.dart' as model;
import '../services/storage_service.dart';
import 'full_screen_media.dart';

class CreatePostScreen extends StatefulWidget {
  final StorageService storageService;

  const CreatePostScreen({Key? key, required this.storageService})
    : super(key: key);

  @override
  _CreatePostScreenState createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<XFile> _mediaFiles = [];
  model.Visibility _visibility = model.Visibility.public;

  final ImagePicker _picker = ImagePicker();
  bool _isPosting = false;
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final text = _textController.text;
    final selection = _textController.selection;
    if (selection.baseOffset < 0) return;

    // Simple logic to detect if we are typing a hashtag or mention
    // Get the word being typed
    String textBeforeCursor = text.substring(0, selection.baseOffset);
    List<String> words = textBeforeCursor.split(RegExp(r'\s+'));
    if (words.isNotEmpty) {
      String lastWord = words.last;
      if (lastWord.startsWith('#')) {
        setState(() {
          _suggestions = [
            '#flutter',
            '#dart',
            '#coding',
            '#socialmedia',
            '#fun',
          ];
        });
      } else if (lastWord.startsWith('@')) {
        setState(() {
          _suggestions = ['@alice', '@bob', '@charlie', '@dave', '@eve'];
        });
      } else {
        setState(() {
          _suggestions = [];
        });
      }
    }
  }

  void _addSuggestion(String suggestion) {
    final text = _textController.text;
    final selection = _textController.selection;
    String textBeforeCursor = text.substring(0, selection.baseOffset);
    List<String> words = textBeforeCursor.split(RegExp(r'\s+'));
    if (words.isNotEmpty) {
      String lastWord = words.last;
      String newTextBeforeCursor =
          textBeforeCursor.substring(
            0,
            textBeforeCursor.length - lastWord.length,
          ) +
          suggestion +
          ' ';
      String newText =
          newTextBeforeCursor + text.substring(selection.baseOffset);

      _textController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newTextBeforeCursor.length),
      );
      setState(() {
        _suggestions = [];
      });
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _mediaFiles.addAll(pickedFiles);
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        _mediaFiles.add(file);
      });
    }
  }

  void _removeMedia(int index) {
    setState(() {
      _mediaFiles.removeAt(index);
    });
  }

  Future<void> _createPost() async {
    if (_textController.text.trim().isEmpty && _mediaFiles.isEmpty) return;

    setState(() {
      _isPosting = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final newPost = model.Post(
      id: const Uuid().v4(),
      text: _textController.text,
      mediaPaths: _mediaFiles.map((file) => file.path).toList(),
      timestamp: DateTime.now(),
      visibility: _visibility,
    );

    await widget.storageService.addPost(newPost);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  void _showMediaPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text('Photo'),
            onTap: () {
              Navigator.pop(context);
              _pickImages();
            },
          ),
          ListTile(
            leading: const Icon(Icons.videocam),
            title: const Text('Video'),
            onTap: () {
              Navigator.pop(context);
              _pickVideo();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Create Post'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ElevatedButton(
              onPressed:
                  (_textController.text.isNotEmpty || _mediaFiles.isNotEmpty) &&
                      !_isPosting
                  ? _createPost
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Theme.of(context).primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: _isPosting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).primaryColor,
                      ),
                    )
                  : const Text(
                      'Post',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isPosting)
            LinearProgressIndicator(color: Theme.of(context).primaryColor),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Row
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'User',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButton<model.Visibility>(
                              value: _visibility,
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                                color: Theme.of(context).primaryColor,
                              ),
                              isDense: true,
                              underline: const SizedBox(),
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              onChanged: (model.Visibility? newValue) {
                                if (newValue != null) {
                                  setState(() => _visibility = newValue);
                                }
                              },
                              items: model.Visibility.values.map((
                                model.Visibility value,
                              ) {
                                String text;
                                IconData icon;
                                switch (value) {
                                  case model.Visibility.public:
                                    text = 'Public';
                                    icon = Icons.public;
                                    break;
                                  case model.Visibility.friends:
                                    text = 'Friends';
                                    icon = Icons.people;
                                    break;
                                  case model.Visibility.onlyMe:
                                    text = 'Only Me';
                                    icon = Icons.lock;
                                    break;
                                }
                                return DropdownMenuItem(
                                  value: value,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        icon,
                                        size: 12,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(text),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // TextField
                  TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Share your food journey...',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 18),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 18),
                    maxLines: null,
                    minLines: 3,
                  ),

                  // Suggestions (Hashtags/Mentions)
                  if (_suggestions.isNotEmpty)
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _suggestions.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ActionChip(
                              label: Text(_suggestions[index]),
                              onPressed: () =>
                                  _addSuggestion(_suggestions[index]),
                              backgroundColor: Theme.of(
                                context,
                              ).primaryColor.withOpacity(0.1),
                              labelStyle: TextStyle(
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Media Section
                  if (_mediaFiles.isEmpty)
                    GestureDetector(
                      onTap: () => _showMediaPicker(context),
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            style: BorderStyle.none,
                          ),
                        ),
                        child: CustomPaint(
                          painter: _DashedBorderPainter(
                            color: Colors.grey.shade300,
                            strokeWidth: 2,
                            gap: 5,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 32,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Add Photos/Videos',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemCount: _mediaFiles.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _mediaFiles.length) {
                          return GestureDetector(
                            onTap: () => _showMediaPicker(context),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Center(
                                child: Icon(Icons.add, color: Colors.grey),
                              ),
                            ),
                          );
                        }

                        final file = _mediaFiles[index];
                        final path = file.path.toLowerCase();
                        final isVideo =
                            path.endsWith('.mp4') ||
                            path.endsWith('.mov') ||
                            path.endsWith('.avi') ||
                            path.endsWith('.wmv');

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FullScreenMedia(
                                      mediaPath: file.path,
                                      isVideo: isVideo,
                                    ),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: isVideo
                                    ? Container(
                                        color: Colors.black87,
                                        child: const Center(
                                          child: Icon(
                                            Icons.play_circle_fill,
                                            color: Colors.white,
                                            size: 32,
                                          ),
                                        ),
                                      )
                                    : Image.file(
                                        File(file.path),
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: () => _removeMedia(index),
                                child: const CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.black54,
                                  child: Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.gap = 5.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final Path path = Path();
    // Simple implementation for rounded rect
    // Top
    for (double i = 0; i < size.width; i += gap * 2) {
      path.moveTo(i, 0);
      path.lineTo(i + gap, 0);
    }
    // Right
    for (double i = 0; i < size.height; i += gap * 2) {
      path.moveTo(size.width, i);
      path.lineTo(size.width, i + gap);
    }
    // Bottom
    for (double i = size.width; i > 0; i -= gap * 2) {
      path.moveTo(i, size.height);
      path.lineTo(i - gap, size.height);
    }
    // Left
    for (double i = size.height; i > 0; i -= gap * 2) {
      path.moveTo(0, i);
      path.lineTo(0, i - gap);
    }

    // Note: This is square corners roughly. Rounded is harder.
    // For now, let's just draw a rounded rect path and dash it if possible, but path metrics is expensive.
    // Let's stick to lines.
    // Actually, drawing a RRect with dashes is complex withoutPathMetric.
    // I'll just draw a standard rounded rect border with dashed effect approximation or simpler: a solid light border and tell user it's close enough?
    // No, I'll allow the manual drawing I did above but offset for padding.
    // Actually, better: just use standard DottedBorder package logic if I had it.
    // I Will use a simpler approach: Just a border with a specific style or simply a grey container as in mockup it looks mostly like a placeholder.
    // The mockup has DASHED border.
    // I will try to use the path drawing logic above correctly.
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
