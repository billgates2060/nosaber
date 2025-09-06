import 'dart:async';
import 'dart:io';
import '../models/content.dart';
import '../models/discipline.dart';
import '../models/user_session.dart';
import '../services/local_storage_service.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';
import '../services/file_service.dart';

class ContentRepository {
  static ContentRepository? _instance;
  static ContentRepository get instance => _instance ??= ContentRepository._();
  
  ContentRepository._();

  final LocalStorageService _localStorage = LocalStorageService.instance;
  final ApiService _apiService = ApiService.instance;
  final SyncService _syncService = SyncService.instance;
  final FileService _fileService = FileService.instance;

  // Stream controllers para notificar mudanças
  final StreamController<List<Content>> _contentsController = StreamController<List<Content>>.broadcast();
  final StreamController<Content> _contentController = StreamController<Content>.broadcast();
  final StreamController<List<Discipline>> _disciplinesController = StreamController<List<Discipline>>.broadcast();

  Stream<List<Content>> get contentsStream => _contentsController.stream;
  Stream<Content> get contentStream => _contentController.stream;
  Stream<List<Discipline>> get disciplinesStream => _disciplinesController.stream;

  // Cache local
  List<Content> _cachedContents = [];
  List<Discipline> _cachedDisciplines = [];
  String? _currentFilter;
  String? _currentSearch;

  Future<void> initialize() async {
    // Carregar dados iniciais do cache local
    await _loadCachedData();
    
    // Tentar sincronizar se online
    if (_syncService.isOnline) {
      await _syncService.syncAll();
    }
  }

  Future<void> _loadCachedData() async {
    _cachedContents = await _localStorage.getAllContents();
    _cachedDisciplines = await _localStorage.getAllDisciplines();
    
    _contentsController.add(_cachedContents);
    _disciplinesController.add(_cachedDisciplines);
  }

  // Métodos para Contents
  Future<List<Content>> getContents({
    String? discipline,
    String? search,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh || _cachedContents.isEmpty) {
      await _refreshContents();
    }

    var filteredContents = _cachedContents;

    // Aplicar filtros
    if (discipline != null && discipline.isNotEmpty) {
      filteredContents = filteredContents
          .where((content) => content.discipline == discipline)
          .toList();
    }

    if (search != null && search.isNotEmpty) {
      final lowerSearch = search.toLowerCase();
      filteredContents = filteredContents.where((content) {
        return content.title.toLowerCase().contains(lowerSearch) ||
               content.description.toLowerCase().contains(lowerSearch) ||
               content.userName.toLowerCase().contains(lowerSearch);
      }).toList();
    }

    // Ordenar por data de criação (mais recentes primeiro)
    filteredContents.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return filteredContents;
  }

  Future<Content?> getContent(String id) async {
    // Primeiro tentar do cache local
    var content = _cachedContents.firstWhere(
      (c) => c.id == id,
      orElse: () => throw StateError('Content not found'),
    );

    if (content == null) {
      content = await _localStorage.getContent(id);
    }

    if (content != null) {
      _contentController.add(content);
    }

    return content;
  }

  Future<Content> createContent({
    required String title,
    required String description,
    required String discipline,
    String? filePath,
    String? fileName,
    String? fileType,
    int? fileSize,
  }) async {
    final userSession = await _localStorage.getCurrentUserSession();
    if (userSession == null) {
      throw Exception('Usuário não encontrado. Faça login novamente.');
    }

    String? fileUrl;
    String? localFilePath;

    // Se há arquivo, processar
    if (filePath != null && fileName != null) {
      localFilePath = await _fileService.saveFileLocally(File(filePath), fileName);
      
      // Se online, fazer upload
      if (_syncService.isOnline) {
        try {
          fileUrl = await _apiService.uploadFile(filePath, fileName);
        } catch (e) {
          // Se falhar o upload, manter apenas local
        }
      }
    }

    final content = Content.create(
      title: title,
      description: description,
      discipline: discipline,
      fileUrl: fileUrl,
      fileName: fileName,
      fileType: fileType,
      fileSize: fileSize,
      userName: userSession.userName,
      classGroup: userSession.classGroup,
      localFilePath: localFilePath,
    );

    // Salvar localmente
    await _localStorage.saveContent(content);
    _cachedContents.add(content);

    // Enfileirar para sincronização se offline
    if (!_syncService.isOnline) {
      await _syncService.queueCreateContent(content);
    } else {
      // Se online, tentar sincronizar imediatamente
      try {
        final syncedContent = await _apiService.createContent(content);
        final updatedContent = content.copyWith(
          fileUrl: syncedContent.fileUrl,
          isSynced: true,
        );
        await _localStorage.saveContent(updatedContent);
        _cachedContents[_cachedContents.indexWhere((c) => c.id == content.id)] = updatedContent;
      } catch (e) {
        // Se falhar, manter como não sincronizado
        await _syncService.queueCreateContent(content);
      }
    }

    _contentsController.add(_cachedContents);
    _contentController.add(content);

    return content;
  }

  Future<Content> updateContent(Content content) async {
    final userSession = await _localStorage.getCurrentUserSession();
    if (userSession == null) {
      throw Exception('Usuário não encontrado. Faça login novamente.');
    }

    if (content.userName != userSession.userName) {
      throw Exception('Você só pode editar seus próprios conteúdos.');
    }

    final updatedContent = content.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
    );

    // Atualizar localmente
    await _localStorage.saveContent(updatedContent);
    final index = _cachedContents.indexWhere((c) => c.id == content.id);
    if (index != -1) {
      _cachedContents[index] = updatedContent;
    }

    // Enfileirar para sincronização
    if (!_syncService.isOnline) {
      await _syncService.queueUpdateContent(updatedContent);
    } else {
      try {
        final syncedContent = await _apiService.updateContent(content.id, updatedContent);
        final finalContent = updatedContent.copyWith(isSynced: true);
        await _localStorage.saveContent(finalContent);
        _cachedContents[index] = finalContent;
      } catch (e) {
        await _syncService.queueUpdateContent(updatedContent);
      }
    }

    _contentsController.add(_cachedContents);
    _contentController.add(updatedContent);

    return updatedContent;
  }

  Future<void> deleteContent(String id) async {
    final content = await _localStorage.getContent(id);
    if (content == null) {
      throw Exception('Conteúdo não encontrado.');
    }

    final userSession = await _localStorage.getCurrentUserSession();
    if (userSession == null) {
      throw Exception('Usuário não encontrado. Faça login novamente.');
    }

    if (content.userName != userSession.userName && !userSession.isModerator) {
      throw Exception('Você só pode excluir seus próprios conteúdos.');
    }

    // Remover localmente
    await _localStorage.deleteContent(id);
    _cachedContents.removeWhere((c) => c.id == id);

    // Enfileirar para sincronização
    if (!_syncService.isOnline) {
      await _syncService.queueDeleteContent(id);
    } else {
      try {
        await _apiService.deleteContent(id);
      } catch (e) {
        await _syncService.queueDeleteContent(id);
      }
    }

    // Remover arquivo local se existir
    if (content.localFilePath != null) {
      await _fileService.deleteLocalFile(content.localFilePath!);
    }

    _contentsController.add(_cachedContents);
  }

  // Métodos para Comentários
  Future<Comment> addComment(String contentId, String text) async {
    final userSession = await _localStorage.getCurrentUserSession();
    if (userSession == null) {
      throw Exception('Usuário não encontrado. Faça login novamente.');
    }

    final comment = Comment.create(
      contentId: contentId,
      text: text,
      userName: userSession.userName,
    );

    // Adicionar localmente
    final content = await _localStorage.getContent(contentId);
    if (content != null) {
      final updatedContent = content.copyWith(
        comments: [...content.comments, comment],
      );
      await _localStorage.saveContent(updatedContent);
      
      final index = _cachedContents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        _cachedContents[index] = updatedContent;
      }
    }

    // Enfileirar para sincronização
    if (!_syncService.isOnline) {
      await _syncService.queueAddComment(comment);
    } else {
      try {
        await _apiService.addComment(contentId, comment);
        final syncedComment = comment.copyWith(isSynced: true);
        // Atualizar comentário local
        if (content != null) {
          final updatedComments = content.comments.map((c) => 
            c.id == comment.id ? syncedComment : c
          ).toList();
          final updatedContent = content.copyWith(comments: updatedComments);
          await _localStorage.saveContent(updatedContent);
          
          final index = _cachedContents.indexWhere((c) => c.id == contentId);
          if (index != -1) {
            _cachedContents[index] = updatedContent;
          }
        }
      } catch (e) {
        await _syncService.queueAddComment(comment);
      }
    }

    _contentsController.add(_cachedContents);
    if (content != null) {
      _contentController.add(content);
    }

    return comment;
  }

  // Métodos para Likes
  Future<void> likeContent(String contentId) async {
    final userSession = await _localStorage.getCurrentUserSession();
    if (userSession == null) {
      throw Exception('Usuário não encontrado. Faça login novamente.');
    }

    final content = await _localStorage.getContent(contentId);
    if (content == null) {
      throw Exception('Conteúdo não encontrado.');
    }

    if (content.isLikedBy(userSession.userName)) {
      throw Exception('Você já curtiu este conteúdo.');
    }

    // Atualizar localmente
    final updatedContent = content.copyWith(
      likes: content.likes + 1,
      likedBy: [...content.likedBy, userSession.userName],
    );
    await _localStorage.saveContent(updatedContent);
    
    final index = _cachedContents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      _cachedContents[index] = updatedContent;
    }

    // Enfileirar para sincronização
    if (!_syncService.isOnline) {
      await _syncService.queueLikeContent(contentId, userSession.userName);
    } else {
      try {
        await _apiService.likeContent(contentId, userSession.userName);
      } catch (e) {
        await _syncService.queueLikeContent(contentId, userSession.userName);
      }
    }

    _contentsController.add(_cachedContents);
    _contentController.add(updatedContent);
  }

  Future<void> unlikeContent(String contentId) async {
    final userSession = await _localStorage.getCurrentUserSession();
    if (userSession == null) {
      throw Exception('Usuário não encontrado. Faça login novamente.');
    }

    final content = await _localStorage.getContent(contentId);
    if (content == null) {
      throw Exception('Conteúdo não encontrado.');
    }

    if (!content.isLikedBy(userSession.userName)) {
      throw Exception('Você não curtiu este conteúdo.');
    }

    // Atualizar localmente
    final updatedContent = content.copyWith(
      likes: content.likes - 1,
      likedBy: content.likedBy.where((name) => name != userSession.userName).toList(),
    );
    await _localStorage.saveContent(updatedContent);
    
    final index = _cachedContents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      _cachedContents[index] = updatedContent;
    }

    // Enfileirar para sincronização
    if (!_syncService.isOnline) {
      await _syncService.queueUnlikeContent(contentId, userSession.userName);
    } else {
      try {
        await _apiService.unlikeContent(contentId, userSession.userName);
      } catch (e) {
        await _syncService.queueUnlikeContent(contentId, userSession.userName);
      }
    }

    _contentsController.add(_cachedContents);
    _contentController.add(updatedContent);
  }

  // Métodos para Disciplinas
  Future<List<Discipline>> getDisciplines() async {
    if (_cachedDisciplines.isEmpty) {
      await _refreshDisciplines();
    }
    return _cachedDisciplines;
  }

  // Métodos para Downloads
  Future<String> downloadContentFile(Content content) async {
    if (content.fileUrl == null) {
      throw Exception('Arquivo não disponível para download.');
    }

    final fileName = content.fileName ?? 'arquivo_${content.id}';
    return await _fileService.downloadFile(
      url: content.fileUrl!,
      fileName: fileName,
    );
  }

  // Métodos para Estatísticas
  Future<List<Content>> getPopularContents() async {
    final contents = await getContents();
    contents.sort((a, b) => (b.likes + b.comments.length).compareTo(a.likes + a.comments.length));
    return contents.take(10).toList();
  }

  Future<List<Content>> getRecentContents() async {
    final contents = await getContents();
    contents.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return contents.take(10).toList();
  }

  Future<Map<String, int>> getTopContributors() async {
    final contents = await getContents();
    final contributors = <String, int>{};
    
    for (final content in contents) {
      contributors[content.userName] = (contributors[content.userName] ?? 0) + 1;
    }
    
    final sortedContributors = Map.fromEntries(
      contributors.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value))
    );
    
    return Map.fromEntries(sortedContributors.entries.take(10));
  }

  // Métodos privados
  Future<void> _refreshContents() async {
    if (_syncService.isOnline) {
      try {
        final serverContents = await _apiService.getContents(limit: 100);
        for (final content in serverContents) {
          await _localStorage.saveContent(content);
        }
      } catch (e) {
        // Se falhar, usar apenas dados locais
      }
    }
    
    _cachedContents = await _localStorage.getAllContents();
  }

  Future<void> _refreshDisciplines() async {
    if (_syncService.isOnline) {
      try {
        final serverDisciplines = await _apiService.getDisciplines();
        for (final discipline in serverDisciplines) {
          await _localStorage.saveDiscipline(discipline);
        }
      } catch (e) {
        // Se falhar, usar apenas dados locais
      }
    }
    
    _cachedDisciplines = await _localStorage.getAllDisciplines();
  }

  // Métodos de limpeza
  Future<void> clearCache() async {
    await _localStorage.clearCache();
    _cachedContents = [];
    _cachedDisciplines = [];
    _contentsController.add(_cachedContents);
    _disciplinesController.add(_cachedDisciplines);
  }

  Future<void> dispose() async {
    await _contentsController.close();
    await _contentController.close();
    await _disciplinesController.close();
  }
}
