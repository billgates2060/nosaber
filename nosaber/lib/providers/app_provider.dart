import 'package:flutter/material.dart';
import '../models/user_session.dart';
import '../models/content.dart';
import '../models/discipline.dart';
import '../services/local_storage_service.dart';
import '../services/sync_service.dart';
import '../repositories/content_repository.dart';

class AppProvider extends ChangeNotifier {
  final LocalStorageService _localStorage = LocalStorageService.instance;
  final SyncService _syncService = SyncService.instance;
  final ContentRepository _contentRepository = ContentRepository.instance;

  // Estado da aplicação
  UserSession? _currentUser;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _error;
  ThemeMode _themeMode = ThemeMode.system;
  String _currentLanguage = 'pt';

  // Estado de conectividade e sincronização
  bool _isOnline = false;
  bool _isSyncing = false;
  int _pendingActionsCount = 0;

  // Estado dos conteúdos
  List<Content> _contents = [];
  List<Discipline> _disciplines = [];
  String? _selectedDiscipline;
  String? _searchQuery;

  // Getters
  UserSession? get currentUser => _currentUser;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ThemeMode get themeMode => _themeMode;
  String get currentLanguage => _currentLanguage;
  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
  int get pendingActionsCount => _pendingActionsCount;
  List<Content> get contents => _contents;
  List<Discipline> get disciplines => _disciplines;
  String? get selectedDiscipline => _selectedDiscipline;
  String? get searchQuery => _searchQuery;

  // Inicialização
  Future<void> initialize() async {
    if (_isInitialized) return;

    _setLoading(true);
    _setError(null);

    try {
      // Inicializar serviços
      await _localStorage.initialize();
      await _syncService.initialize();
      await _contentRepository.initialize();

      // Configurar listeners
      _setupListeners();

      // Carregar dados iniciais
      await _loadInitialData();

      _isInitialized = true;
    } catch (e) {
      _setError('Erro ao inicializar aplicação: $e');
    } finally {
      _setLoading(false);
    }
  }

  void _setupListeners() {
    // Listener para mudanças de conectividade
    _syncService.onConnectionStatusChanged = (isOnline) {
      _isOnline = isOnline;
      notifyListeners();
    };

    // Listener para status de sincronização
    _syncService.onSyncStatusChanged = (isSyncing) {
      _isSyncing = isSyncing;
      notifyListeners();
    };

    // Listener para erros de sincronização
    _syncService.onSyncError = (error) {
      _setError(error);
    };

    // Listener para conteúdos
    _contentRepository.contentsStream.listen((contents) {
      _contents = contents;
      notifyListeners();
    });

    // Listener para disciplinas
    _contentRepository.disciplinesStream.listen((disciplines) {
      _disciplines = disciplines;
      notifyListeners();
    });
  }

  Future<void> _loadInitialData() async {
    // Carregar sessão do usuário
    _currentUser = await _localStorage.getCurrentUserSession();

    // Carregar configurações
    _themeMode = _getThemeModeFromString(
      await _localStorage.getSetting('theme', 'system')
    );
    _currentLanguage = await _localStorage.getSetting('language', 'pt');

    // Carregar conteúdos e disciplinas
    await _loadContents();
    await _loadDisciplines();

    // Atualizar contador de ações pendentes
    await _updatePendingActionsCount();
  }

  // Métodos para gerenciamento de usuário
  Future<void> setUserSession({
    required String userName,
    String? classGroup,
  }) async {
    final userSession = UserSession.create(
      userName: userName,
      classGroup: classGroup,
    );

    await _localStorage.saveUserSession(userSession);
    _currentUser = userSession;
    notifyListeners();
  }

  Future<void> clearUserSession() async {
    await _localStorage.clearUserSession();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateUserPreferences(Map<String, dynamic> preferences) async {
    if (_currentUser == null) return;

    final updatedUser = _currentUser!.copyWith(preferences: preferences);
    await _localStorage.saveUserSession(updatedUser);
    _currentUser = updatedUser;
    notifyListeners();
  }

  // Métodos para configurações
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _localStorage.setSetting('theme', mode.name);
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    await _localStorage.setSetting('language', language);
    notifyListeners();
  }

  // Métodos para conteúdos
  Future<void> _loadContents() async {
    try {
      _contents = await _contentRepository.getContents(
        discipline: _selectedDiscipline,
        search: _searchQuery,
      );
    } catch (e) {
      _setError('Erro ao carregar conteúdos: $e');
    }
  }

  Future<void> _loadDisciplines() async {
    try {
      _disciplines = await _contentRepository.getDisciplines();
    } catch (e) {
      _setError('Erro ao carregar disciplinas: $e');
    }
  }

  Future<void> refreshContents() async {
    _setLoading(true);
    try {
      await _loadContents();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> setDisciplineFilter(String? discipline) async {
    _selectedDiscipline = discipline;
    await _loadContents();
  }

  Future<void> setSearchQuery(String? query) async {
    _searchQuery = query;
    await _loadContents();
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
    try {
      final content = await _contentRepository.createContent(
        title: title,
        description: description,
        discipline: discipline,
        filePath: filePath,
        fileName: fileName,
        fileType: fileType,
        fileSize: fileSize,
      );
      
      await _loadContents();
      return content;
    } catch (e) {
      _setError('Erro ao criar conteúdo: $e');
      rethrow;
    }
  }

  Future<void> updateContent(Content content) async {
    try {
      await _contentRepository.updateContent(content);
      await _loadContents();
    } catch (e) {
      _setError('Erro ao atualizar conteúdo: $e');
      rethrow;
    }
  }

  Future<void> deleteContent(String id) async {
    try {
      await _contentRepository.deleteContent(id);
      await _loadContents();
    } catch (e) {
      _setError('Erro ao excluir conteúdo: $e');
      rethrow;
    }
  }

  Future<void> likeContent(String id) async {
    try {
      await _contentRepository.likeContent(id);
    } catch (e) {
      _setError('Erro ao curtir conteúdo: $e');
      rethrow;
    }
  }

  Future<void> unlikeContent(String id) async {
    try {
      await _contentRepository.unlikeContent(id);
    } catch (e) {
      _setError('Erro ao descurtir conteúdo: $e');
      rethrow;
    }
  }

  Future<void> addComment(String contentId, String text) async {
    try {
      await _contentRepository.addComment(contentId, text);
    } catch (e) {
      _setError('Erro ao adicionar comentário: $e');
      rethrow;
    }
  }

  // Métodos para sincronização
  Future<void> forceSync() async {
    if (_isSyncing) return;
    
    try {
      await _syncService.forceSync();
      await _updatePendingActionsCount();
    } catch (e) {
      _setError('Erro na sincronização: $e');
    }
  }

  Future<void> _updatePendingActionsCount() async {
    _pendingActionsCount = await _syncService.getPendingActionsCount();
    notifyListeners();
  }

  // Métodos para estatísticas
  Future<List<Content>> getPopularContents() async {
    try {
      return await _contentRepository.getPopularContents();
    } catch (e) {
      _setError('Erro ao carregar conteúdos populares: $e');
      return [];
    }
  }

  Future<List<Content>> getRecentContents() async {
    try {
      return await _contentRepository.getRecentContents();
    } catch (e) {
      _setError('Erro ao carregar conteúdos recentes: $e');
      return [];
    }
  }

  Future<Map<String, int>> getTopContributors() async {
    try {
      return await _contentRepository.getTopContributors();
    } catch (e) {
      _setError('Erro ao carregar principais colaboradores: $e');
      return {};
    }
  }

  // Métodos para downloads
  Future<String> downloadContentFile(Content content) async {
    try {
      return await _contentRepository.downloadContentFile(content);
    } catch (e) {
      _setError('Erro no download: $e');
      rethrow;
    }
  }

  // Métodos para limpeza
  Future<void> clearCache() async {
    try {
      await _contentRepository.clearCache();
      _contents = [];
      notifyListeners();
    } catch (e) {
      _setError('Erro ao limpar cache: $e');
    }
  }

  // Métodos auxiliares
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }

  ThemeMode _getThemeModeFromString(String theme) {
    switch (theme) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  // Métodos para verificação de permissões
  bool canEditContent(Content content) {
    return _currentUser != null && 
           (content.userName == _currentUser!.userName || _currentUser!.isModerator);
  }

  bool canDeleteContent(Content content) {
    return _currentUser != null && 
           (content.userName == _currentUser!.userName || _currentUser!.isModerator);
  }

  bool hasLikedContent(Content content) {
    return _currentUser != null && content.isLikedBy(_currentUser!.userName);
  }

  // Métodos para formatação
  String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} dia${difference.inDays > 1 ? 's' : ''} atrás';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hora${difference.inHours > 1 ? 's' : ''} atrás';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''} atrás';
    } else {
      return 'Agora';
    }
  }

  @override
  void dispose() {
    _contentRepository.dispose();
    _syncService.dispose();
    super.dispose();
  }
}
