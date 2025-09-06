import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:workmanager/workmanager.dart';
import '../models/content.dart';
import '../models/pending_action.dart';
import '../models/user_session.dart';
import 'local_storage_service.dart';
import 'api_service.dart';

class SyncService {
  static SyncService? _instance;
  static SyncService get instance => _instance ??= SyncService._();
  
  SyncService._();

  final LocalStorageService _localStorage = LocalStorageService.instance;
  final ApiService _apiService = ApiService.instance;
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;
  bool _isOnline = false;
  bool _isSyncing = false;

  // Callbacks para notificar mudanças
  Function(bool)? onConnectionStatusChanged;
  Function(bool)? onSyncStatusChanged;
  Function(String)? onSyncError;

  Future<void> initialize() async {
    await _initializeWorkManager();
    await _startConnectivityMonitoring();
    await _startPeriodicSync();
  }

  Future<void> _initializeWorkManager() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );

    // Registrar tarefa de sincronização periódica
    await Workmanager().registerPeriodicTask(
      'sync-task',
      'syncTask',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  Future<void> _startConnectivityMonitoring() async {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) async {
        final wasOnline = _isOnline;
        _isOnline = results.any((result) => 
          result == ConnectivityResult.mobile ||
          result == ConnectivityResult.wifi ||
          result == ConnectivityResult.ethernet
        );

        if (_isOnline != wasOnline) {
          onConnectionStatusChanged?.call(_isOnline);
          
          if (_isOnline && !_isSyncing) {
            // Tentar sincronizar quando voltar online
            await syncAll();
          }
        }
      },
    );

    // Verificar status inicial
    final results = await _connectivity.checkConnectivity();
    _isOnline = results.any((result) => 
      result == ConnectivityResult.mobile ||
      result == ConnectivityResult.wifi ||
      result == ConnectivityResult.ethernet
    );
  }

  Future<void> _startPeriodicSync() async {
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
      if (_isOnline && !_isSyncing) {
        await syncAll();
      }
    });
  }

  Future<void> syncAll() async {
    if (_isSyncing || !_isOnline) return;

    _isSyncing = true;
    onSyncStatusChanged?.call(true);

    try {
      // 1. Sincronizar conteúdos do servidor
      await _syncContentsFromServer();

      // 2. Sincronizar ações pendentes
      await _syncPendingActions();

      // 3. Atualizar estatísticas
      await _updateStatistics();

    } catch (e) {
      onSyncError?.call('Erro na sincronização: $e');
    } finally {
      _isSyncing = false;
      onSyncStatusChanged?.call(false);
    }
  }

  Future<void> _syncContentsFromServer() async {
    try {
      // Buscar últimos conteúdos do servidor
      final serverContents = await _apiService.getContents(limit: 100);
      
      for (final serverContent in serverContents) {
        final localContent = await _localStorage.getContent(serverContent.id);
        
        if (localContent == null) {
          // Novo conteúdo - salvar localmente
          await _localStorage.saveContent(serverContent);
        } else if (serverContent.updatedAt.isAfter(localContent.updatedAt)) {
          // Conteúdo atualizado - atualizar localmente
          final updatedContent = localContent.copyWith(
            title: serverContent.title,
            description: serverContent.description,
            discipline: serverContent.discipline,
            fileUrl: serverContent.fileUrl,
            fileName: serverContent.fileName,
            fileType: serverContent.fileType,
            fileSize: serverContent.fileSize,
            updatedAt: serverContent.updatedAt,
            comments: serverContent.comments,
            likes: serverContent.likes,
            likedBy: serverContent.likedBy,
            isSynced: true,
          );
          await _localStorage.saveContent(updatedContent);
        }
      }
    } catch (e) {
      throw Exception('Erro ao sincronizar conteúdos: $e');
    }
  }

  Future<void> _syncPendingActions() async {
    try {
      final pendingActions = await _localStorage.getRetryableActions();
      
      for (final action in pendingActions) {
        try {
          await _executePendingAction(action);
          await _localStorage.deletePendingAction(action.id);
        } catch (e) {
          // Atualizar contador de tentativas
          final updatedAction = action.copyWith(
            retryCount: action.retryCount + 1,
            lastRetryAt: DateTime.now(),
            errorMessage: e.toString(),
          );
          await _localStorage.savePendingAction(updatedAction);
        }
      }
    } catch (e) {
      throw Exception('Erro ao sincronizar ações pendentes: $e');
    }
  }

  Future<void> _executePendingAction(PendingAction action) async {
    switch (action.type) {
      case ActionType.createContent:
        final content = Content.fromJson(action.data);
        await _apiService.createContent(content);
        break;
      case ActionType.updateContent:
        final content = Content.fromJson(action.data);
        await _apiService.updateContent(action.entityId, content);
        break;
      case ActionType.deleteContent:
        await _apiService.deleteContent(action.entityId);
        break;
      case ActionType.addComment:
        final comment = Comment.fromJson(action.data);
        await _apiService.addComment(action.entityId, comment);
        break;
      case ActionType.likeContent:
        await _apiService.likeContent(action.entityId, action.data['userName']);
        break;
      case ActionType.unlikeContent:
        await _apiService.unlikeContent(action.entityId, action.data['userName']);
        break;
    }
  }

  Future<void> _updateStatistics() async {
    try {
      final stats = await _apiService.getStatistics();
      // Atualizar contadores de disciplinas
      for (final entry in stats['disciplineCounts'].entries) {
        await _localStorage.updateDisciplineContentCount(entry.key, entry.value);
      }
    } catch (e) {
      // Não é crítico se falhar
    }
  }

  // Métodos públicos para ações offline
  Future<void> queueCreateContent(Content content) async {
    final action = PendingAction.create(
      type: ActionType.createContent,
      entityId: content.id,
      data: content.toJson(),
    );
    await _localStorage.savePendingAction(action);
    
    // Salvar localmente também
    await _localStorage.saveContent(content);
  }

  Future<void> queueUpdateContent(Content content) async {
    final action = PendingAction.create(
      type: ActionType.updateContent,
      entityId: content.id,
      data: content.toJson(),
    );
    await _localStorage.savePendingAction(action);
    
    // Atualizar localmente também
    await _localStorage.saveContent(content);
  }

  Future<void> queueDeleteContent(String contentId) async {
    final action = PendingAction.create(
      type: ActionType.deleteContent,
      entityId: contentId,
      data: {},
    );
    await _localStorage.savePendingAction(action);
    
    // Remover localmente também
    await _localStorage.deleteContent(contentId);
  }

  Future<void> queueAddComment(Comment comment) async {
    final action = PendingAction.create(
      type: ActionType.addComment,
      entityId: comment.contentId,
      data: comment.toJson(),
    );
    await _localStorage.savePendingAction(action);
    
    // Adicionar localmente também
    final content = await _localStorage.getContent(comment.contentId);
    if (content != null) {
      final updatedContent = content.copyWith(
        comments: [...content.comments, comment],
      );
      await _localStorage.saveContent(updatedContent);
    }
  }

  Future<void> queueLikeContent(String contentId, String userName) async {
    final action = PendingAction.create(
      type: ActionType.likeContent,
      entityId: contentId,
      data: {'userName': userName},
    );
    await _localStorage.savePendingAction(action);
    
    // Atualizar localmente também
    final content = await _localStorage.getContent(contentId);
    if (content != null && !content.isLikedBy(userName)) {
      final updatedContent = content.copyWith(
        likes: content.likes + 1,
        likedBy: [...content.likedBy, userName],
      );
      await _localStorage.saveContent(updatedContent);
    }
  }

  Future<void> queueUnlikeContent(String contentId, String userName) async {
    final action = PendingAction.create(
      type: ActionType.unlikeContent,
      entityId: contentId,
      data: {'userName': userName},
    );
    await _localStorage.savePendingAction(action);
    
    // Atualizar localmente também
    final content = await _localStorage.getContent(contentId);
    if (content != null && content.isLikedBy(userName)) {
      final updatedContent = content.copyWith(
        likes: content.likes - 1,
        likedBy: content.likedBy.where((name) => name != userName).toList(),
      );
      await _localStorage.saveContent(updatedContent);
    }
  }

  // Métodos de status
  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  Future<int> getPendingActionsCount() async {
    final actions = await _localStorage.getAllPendingActions();
    return actions.length;
  }

  Future<void> forceSync() async {
    await syncAll();
  }

  Future<void> dispose() async {
    await _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
  }
}

// Callback para WorkManager
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await SyncService.instance.syncAll();
      return Future.value(true);
    } catch (e) {
      return Future.value(false);
    }
  });
}
