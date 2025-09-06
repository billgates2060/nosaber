import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'pending_action.g.dart';

@HiveType(typeId: 2)
enum ActionType {
  @HiveField(0)
  createContent,
  @HiveField(1)
  updateContent,
  @HiveField(2)
  deleteContent,
  @HiveField(3)
  addComment,
  @HiveField(4)
  likeContent,
  @HiveField(5)
  unlikeContent,
}

@HiveType(typeId: 3)
class PendingAction extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  ActionType type;

  @HiveField(2)
  String entityId;

  @HiveField(3)
  Map<String, dynamic> data;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  int retryCount;

  @HiveField(6)
  DateTime? lastRetryAt;

  @HiveField(7)
  String? errorMessage;

  PendingAction({
    required this.id,
    required this.type,
    required this.entityId,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
    this.lastRetryAt,
    this.errorMessage,
  });

  factory PendingAction.create({
    required ActionType type,
    required String entityId,
    required Map<String, dynamic> data,
  }) {
    return PendingAction(
      id: const Uuid().v4(),
      type: type,
      entityId: entityId,
      data: data,
      createdAt: DateTime.now(),
    );
  }

  PendingAction copyWith({
    String? id,
    ActionType? type,
    String? entityId,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    int? retryCount,
    DateTime? lastRetryAt,
    String? errorMessage,
  }) {
    return PendingAction(
      id: id ?? this.id,
      type: type ?? this.type,
      entityId: entityId ?? this.entityId,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastRetryAt: lastRetryAt ?? this.lastRetryAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'entityId': entityId,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
      'lastRetryAt': lastRetryAt?.toIso8601String(),
      'errorMessage': errorMessage,
    };
  }

  factory PendingAction.fromJson(Map<String, dynamic> json) {
    return PendingAction(
      id: json['id'],
      type: ActionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ActionType.createContent,
      ),
      entityId: json['entityId'],
      data: Map<String, dynamic>.from(json['data']),
      createdAt: DateTime.parse(json['createdAt']),
      retryCount: json['retryCount'] ?? 0,
      lastRetryAt: json['lastRetryAt'] != null 
          ? DateTime.parse(json['lastRetryAt']) 
          : null,
      errorMessage: json['errorMessage'],
    );
  }

  bool get canRetry => retryCount < 3;
  
  bool get shouldRetry {
    if (!canRetry) return false;
    if (lastRetryAt == null) return true;
    
    // Retry após 1 minuto, 5 minutos, 15 minutos
    final retryDelays = [1, 5, 15];
    final delayMinutes = retryDelays[retryCount.clamp(0, retryDelays.length - 1)];
    final nextRetryAt = lastRetryAt!.add(Duration(minutes: delayMinutes));
    
    return DateTime.now().isAfter(nextRetryAt);
  }
}
