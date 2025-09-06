import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/content.dart';
import '../models/pending_action.dart';
import '../models/user_session.dart';
import '../models/discipline.dart';

class LocalStorageService {
  static const String _contentBoxName = 'contents';
  static const String _pendingActionsBoxName = 'pending_actions';
  static const String _userSessionBoxName = 'user_session';
  static const String _disciplinesBoxName = 'disciplines';
  static const String _settingsBoxName = 'settings';

  static LocalStorageService? _instance;
  static LocalStorageService get instance => _instance ??= LocalStorageService._();
  
  LocalStorageService._();

  late Box<Content> _contentBox;
  late Box<PendingAction> _pendingActionsBox;
  late Box<UserSession> _userSessionBox;
  late Box<Discipline> _disciplinesBox;
  late Box<Map<dynamic, dynamic>> _settingsBox;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await Hive.initFlutter();
    
    // Registrar adaptadores
    Hive.registerAdapter(ContentAdapter());
    Hive.registerAdapter(CommentAdapter());
    Hive.registerAdapter(PendingActionAdapter());
    Hive.registerAdapter(ActionTypeAdapter());
    Hive.registerAdapter(UserSessionAdapter());
    Hive.registerAdapter(DisciplineAdapter());

    // Abrir boxes
    _contentBox = await Hive.openBox<Content>(_contentBoxName);
    _pendingActionsBox = await Hive.openBox<PendingAction>(_pendingActionsBoxName);
    _userSessionBox = await Hive.openBox<UserSession>(_userSessionBoxName);
    _disciplinesBox = await Hive.openBox<Discipline>(_disciplinesBoxName);
    _settingsBox = await Hive.openBox<Map<dynamic, dynamic>>(_settingsBoxName);

    // Inicializar disciplinas padrão se necessário
    await _initializeDefaultDisciplines();

    _isInitialized = true;
  }

  Future<void> _initializeDefaultDisciplines() async {
    if (_disciplinesBox.isEmpty) {
      for (final discipline in DefaultDisciplines.disciplines) {
        await _disciplinesBox.put(discipline.id, discipline);
      }
    }
  }

  // Métodos para Contents
  Future<List<Content>> getAllContents() async {
    return _contentBox.values.toList();
  }

  Future<Content?> getContent(String id) async {
    return _contentBox.get(id);
  }

  Future<void> saveContent(Content content) async {
    await _contentBox.put(content.id, content);
  }

  Future<void> deleteContent(String id) async {
    await _contentBox.delete(id);
  }

  Future<List<Content>> getContentsByDiscipline(String discipline) async {
    return _contentBox.values
        .where((content) => content.discipline == discipline)
        .toList();
  }

  Future<List<Content>> searchContents(String query) async {
    final lowerQuery = query.toLowerCase();
    return _contentBox.values.where((content) {
      return content.title.toLowerCase().contains(lowerQuery) ||
             content.description.toLowerCase().contains(lowerQuery) ||
             content.discipline.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Future<List<Content>> getLocalContents() async {
    return _contentBox.values.where((content) => content.isLocal).toList();
  }

  Future<List<Content>> getUnsyncedContents() async {
    return _contentBox.values.where((content) => !content.isSynced).toList();
  }

  // Métodos para PendingActions
  Future<List<PendingAction>> getAllPendingActions() async {
    return _pendingActionsBox.values.toList();
  }

  Future<List<PendingAction>> getPendingActionsByType(ActionType type) async {
    return _pendingActionsBox.values
        .where((action) => action.type == type)
        .toList();
  }

  Future<List<PendingAction>> getRetryableActions() async {
    return _pendingActionsBox.values
        .where((action) => action.shouldRetry)
        .toList();
  }

  Future<void> savePendingAction(PendingAction action) async {
    await _pendingActionsBox.put(action.id, action);
  }

  Future<void> deletePendingAction(String id) async {
    await _pendingActionsBox.delete(id);
  }

  Future<void> clearPendingActions() async {
    await _pendingActionsBox.clear();
  }

  // Métodos para UserSession
  Future<UserSession?> getCurrentUserSession() async {
    return _userSessionBox.get('current');
  }

  Future<void> saveUserSession(UserSession session) async {
    await _userSessionBox.put('current', session);
  }

  Future<void> clearUserSession() async {
    await _userSessionBox.delete('current');
  }

  // Métodos para Disciplines
  Future<List<Discipline>> getAllDisciplines() async {
    return _disciplinesBox.values.toList();
  }

  Future<Discipline?> getDiscipline(String id) async {
    return _disciplinesBox.get(id);
  }

  Future<void> saveDiscipline(Discipline discipline) async {
    await _disciplinesBox.put(discipline.id, discipline);
  }

  Future<void> updateDisciplineContentCount(String disciplineId, int count) async {
    final discipline = await getDiscipline(disciplineId);
    if (discipline != null) {
      final updatedDiscipline = discipline.copyWith(contentCount: count);
      await saveDiscipline(updatedDiscipline);
    }
  }

  // Métodos para Settings
  Future<T?> getSetting<T>(String key, [T? defaultValue]) async {
    final settings = _settingsBox.get('app_settings', defaultValue: <String, dynamic>{});
    return settings[key] as T? ?? defaultValue;
  }

  Future<void> setSetting(String key, dynamic value) async {
    final settings = _settingsBox.get('app_settings', defaultValue: <String, dynamic>{});
    settings[key] = value;
    await _settingsBox.put('app_settings', settings);
  }

  // Métodos de limpeza
  Future<void> clearAllData() async {
    await _contentBox.clear();
    await _pendingActionsBox.clear();
    await _userSessionBox.clear();
    await _settingsBox.clear();
    // Manter disciplinas padrão
  }

  Future<void> clearCache() async {
    // Limpar apenas conteúdos não locais
    final localContents = await getLocalContents();
    await _contentBox.clear();
    for (final content in localContents) {
      await _contentBox.put(content.id, content);
    }
  }

  // Métodos de estatísticas
  Future<Map<String, int>> getStatistics() async {
    final contents = await getAllContents();
    final pendingActions = await getAllPendingActions();
    
    return {
      'totalContents': contents.length,
      'localContents': contents.where((c) => c.isLocal).length,
      'unsyncedContents': contents.where((c) => !c.isSynced).length,
      'pendingActions': pendingActions.length,
      'totalLikes': contents.fold(0, (sum, c) => sum + c.likes),
      'totalComments': contents.fold(0, (sum, c) => sum + c.comments.length),
    };
  }

  Future<void> close() async {
    await _contentBox.close();
    await _pendingActionsBox.close();
    await _userSessionBox.close();
    await _disciplinesBox.close();
    await _settingsBox.close();
  }
}
