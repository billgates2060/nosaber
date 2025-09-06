import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'content.g.dart';

@HiveType(typeId: 0)
class Content extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String discipline;

  @HiveField(4)
  String? fileUrl;

  @HiveField(5)
  String? fileName;

  @HiveField(6)
  String? fileType;

  @HiveField(7)
  int? fileSize;

  @HiveField(8)
  String userName;

  @HiveField(9)
  String? classGroup;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  @HiveField(12)
  List<Comment> comments;

  @HiveField(13)
  int likes;

  @HiveField(14)
  List<String> likedBy;

  @HiveField(15)
  bool isLocal;

  @HiveField(16)
  bool isSynced;

  @HiveField(17)
  String? localFilePath;

  Content({
    required this.id,
    required this.title,
    required this.description,
    required this.discipline,
    this.fileUrl,
    this.fileName,
    this.fileType,
    this.fileSize,
    required this.userName,
    this.classGroup,
    required this.createdAt,
    required this.updatedAt,
    this.comments = const [],
    this.likes = 0,
    this.likedBy = const [],
    this.isLocal = false,
    this.isSynced = true,
    this.localFilePath,
  });

  factory Content.create({
    required String title,
    required String description,
    required String discipline,
    String? fileUrl,
    String? fileName,
    String? fileType,
    int? fileSize,
    required String userName,
    String? classGroup,
    String? localFilePath,
  }) {
    final now = DateTime.now();
    return Content(
      id: const Uuid().v4(),
      title: title,
      description: description,
      discipline: discipline,
      fileUrl: fileUrl,
      fileName: fileName,
      fileType: fileType,
      fileSize: fileSize,
      userName: userName,
      classGroup: classGroup,
      createdAt: now,
      updatedAt: now,
      isLocal: localFilePath != null,
      isSynced: fileUrl != null,
      localFilePath: localFilePath,
    );
  }

  Content copyWith({
    String? id,
    String? title,
    String? description,
    String? discipline,
    String? fileUrl,
    String? fileName,
    String? fileType,
    int? fileSize,
    String? userName,
    String? classGroup,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Comment>? comments,
    int? likes,
    List<String>? likedBy,
    bool? isLocal,
    bool? isSynced,
    String? localFilePath,
  }) {
    return Content(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      discipline: discipline ?? this.discipline,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      userName: userName ?? this.userName,
      classGroup: classGroup ?? this.classGroup,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      comments: comments ?? this.comments,
      likes: likes ?? this.likes,
      likedBy: likedBy ?? this.likedBy,
      isLocal: isLocal ?? this.isLocal,
      isSynced: isSynced ?? this.isSynced,
      localFilePath: localFilePath ?? this.localFilePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'discipline': discipline,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'fileType': fileType,
      'fileSize': fileSize,
      'userName': userName,
      'classGroup': classGroup,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'comments': comments.map((c) => c.toJson()).toList(),
      'likes': likes,
      'likedBy': likedBy,
    };
  }

  factory Content.fromJson(Map<String, dynamic> json) {
    return Content(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      discipline: json['discipline'],
      fileUrl: json['fileUrl'],
      fileName: json['fileName'],
      fileType: json['fileType'],
      fileSize: json['fileSize'],
      userName: json['userName'],
      classGroup: json['classGroup'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      comments: (json['comments'] as List?)
          ?.map((c) => Comment.fromJson(c))
          .toList() ?? [],
      likes: json['likes'] ?? 0,
      likedBy: List<String>.from(json['likedBy'] ?? []),
    );
  }

  bool get hasFile => fileUrl != null || localFilePath != null;
  
  String get displayFileSize {
    if (fileSize == null) return '';
    if (fileSize! < 1024) return '${fileSize}B';
    if (fileSize! < 1024 * 1024) return '${(fileSize! / 1024).toStringAsFixed(1)}KB';
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  bool isLikedBy(String userName) => likedBy.contains(userName);
}

@HiveType(typeId: 1)
class Comment extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String contentId;

  @HiveField(2)
  String text;

  @HiveField(3)
  String userName;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  bool isLocal;

  @HiveField(6)
  bool isSynced;

  Comment({
    required this.id,
    required this.contentId,
    required this.text,
    required this.userName,
    required this.createdAt,
    this.isLocal = false,
    this.isSynced = true,
  });

  factory Comment.create({
    required String contentId,
    required String text,
    required String userName,
  }) {
    return Comment(
      id: const Uuid().v4(),
      contentId: contentId,
      text: text,
      userName: userName,
      createdAt: DateTime.now(),
      isLocal: true,
      isSynced: false,
    );
  }

  Comment copyWith({
    String? id,
    String? contentId,
    String? text,
    String? userName,
    DateTime? createdAt,
    bool? isLocal,
    bool? isSynced,
  }) {
    return Comment(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      text: text ?? this.text,
      userName: userName ?? this.userName,
      createdAt: createdAt ?? this.createdAt,
      isLocal: isLocal ?? this.isLocal,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contentId': contentId,
      'text': text,
      'userName': userName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      contentId: json['contentId'],
      text: json['text'],
      userName: json['userName'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
