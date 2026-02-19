import 'package:hive/hive.dart';

enum Visibility { public, friends, onlyMe }

class Post extends HiveObject {
  final String id;
  final String text;
  final List<String> mediaPaths;
  final DateTime timestamp;

  final Visibility visibility;
  bool isLiked;
  int likeCount;

  Post({
    required this.id,
    required this.text,
    required this.mediaPaths,
    required this.timestamp,
    required this.visibility,
    this.isLiked = false,
    this.likeCount = 0,
  });
}

class PostAdapter extends TypeAdapter<Post> {
  @override
  final int typeId = 0;

  @override
  Post read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Post(
      id: fields[0] as String,
      text: fields[1] as String,
      mediaPaths: (fields[2] as List).cast<String>(),
      timestamp: fields[3] as DateTime,
      visibility: fields[4] as Visibility,
      isLiked: fields.containsKey(5) ? fields[5] as bool : false,
      likeCount: fields.containsKey(6) ? fields[6] as int : 0,
    );
  }

  @override
  void write(BinaryWriter writer, Post obj) {
    writer
      ..writeByte(7) // Increased number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.mediaPaths)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.visibility)
      ..writeByte(5)
      ..write(obj.isLiked)
      ..writeByte(6)
      ..write(obj.likeCount);
  }
}

class VisibilityAdapter extends TypeAdapter<Visibility> {
  @override
  final int typeId = 1;

  @override
  Visibility read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return Visibility.public;
      case 1:
        return Visibility.friends;
      case 2:
        return Visibility.onlyMe;
      default:
        return Visibility.public;
    }
  }

  @override
  void write(BinaryWriter writer, Visibility obj) {
    switch (obj) {
      case Visibility.public:
        writer.writeByte(0);
        break;
      case Visibility.friends:
        writer.writeByte(1);
        break;
      case Visibility.onlyMe:
        writer.writeByte(2);
        break;
    }
  }
}
