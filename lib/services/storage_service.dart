import 'package:hive_flutter/hive_flutter.dart';
import '../models/post_model.dart';

class StorageService {
  static const String _postsBoxName = 'posts_box';

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PostAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(VisibilityAdapter());
    }
    await Hive.openBox<Post>(_postsBoxName);
  }

  Box<Post> get postsBox => Hive.box<Post>(_postsBoxName);

  List<Post> getPosts() {
    final posts = postsBox.values.toList();
    posts.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Newest first
    return posts;
  }

  Future<void> addPost(Post post) async {
    await postsBox.add(post);
  }

  Future<void> deletePost(Post post) async {
    await post.delete();
  }
}
