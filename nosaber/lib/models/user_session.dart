import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'user_session.g.dart';

@HiveType(typeId: 4)
class UserSession extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userName;

  @HiveField(2)
  String? classGroup;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime lastActiveAt;

  @HiveField(5)
  bool isModerator;

  @HiveField(6)
  List<String> favoriteDisciplines;

  @HiveField(7)
  Map<String, dynamic> preferences;

  UserSession({
    required this.id,
    required this.userName,
    this.classGroup,
    required this.createdAt,
    required this.lastActiveAt,
    this.isModerator = false,
    this.favoriteDisciplines = const [],
    this.preferences = const {},
  });

  factory UserSession.create({
    required String userName,
    String? classGroup,
  }) {
    final now = DateTime.now();
    return UserSession(
      id: const Uuid().v4(),
      userName: userName,
      classGroup: classGroup,
      createdAt: now,
      lastActiveAt: now,
      preferences: {
        'theme': 'system', // 'light', 'dark', 'system'
        'notifications': true,
        'autoDownload': false,
        'language': 'pt',
      },
    );
  }

  UserSession copyWith({
    String? id,
    String? userName,
    String? classGroup,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    bool? isModerator,
    List<String>? favoriteDisciplines,
    Map<String, dynamic>? preferences,
  }) {
    return UserSession(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      classGroup: classGroup ?? this.classGroup,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      isModerator: isModerator ?? this.isModerator,
      favoriteDisciplines: favoriteDisciplines ?? this.favoriteDisciplines,
      preferences: preferences ?? this.preferences,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'classGroup': classGroup,
      'createdAt': createdAt.toIso8601String(),
      'lastActiveAt': lastActiveAt.toIso8601String(),
      'isModerator': isModerator,
      'favoriteDisciplines': favoriteDisciplines,
      'preferences': preferences,
    };
  }

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      id: json['id'],
      userName: json['userName'],
      classGroup: json['classGroup'],
      createdAt: DateTime.parse(json['createdAt']),
      lastActiveAt: DateTime.parse(json['lastActiveAt']),
      isModerator: json['isModerator'] ?? false,
      favoriteDisciplines: List<String>.from(json['favoriteDisciplines'] ?? []),
      preferences: Map<String, dynamic>.from(json['preferences'] ?? {}),
    );
  }

  void updateLastActive() {
    lastActiveAt = DateTime.now();
    save();
  }

  void addFavoriteDiscipline(String discipline) {
    if (!favoriteDisciplines.contains(discipline)) {
      favoriteDisciplines = [...favoriteDisciplines, discipline];
      save();
    }
  }

  void removeFavoriteDiscipline(String discipline) {
    favoriteDisciplines = favoriteDisciplines
        .where((d) => d != discipline)
        .toList();
    save();
  }

  void updatePreference(String key, dynamic value) {
    preferences = {...preferences, key: value};
    save();
  }

  T? getPreference<T>(String key, [T? defaultValue]) {
    return preferences[key] as T? ?? defaultValue;
  }
}
