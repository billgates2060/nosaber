import 'package:dio/dio.dart';
import '../models/content.dart';
import '../models/pending_action.dart';
import '../models/user_session.dart';
import '../models/discipline.dart';

class ApiService {
  static const String _baseUrl = 'https://nosaber-api.herokuapp.com/api'; // Substitua pela sua URL
  static const Duration _timeout = Duration(seconds: 30);

  static ApiService? _instance;
  static ApiService get instance => _instance ??= ApiService._();
  
  ApiService._();

  late Dio _dio;

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      sendTimeout: _timeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Interceptor para logging
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));

    // Interceptor para tratamento de erros
    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        _handleError(error);
        handler.next(error);
      },
    ));
  }

  void _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw ApiException('Timeout de conexão. Verifique sua internet.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          throw ApiException('Não autorizado. Faça login novamente.');
        } else if (statusCode == 403) {
          throw ApiException('Acesso negado.');
        } else if (statusCode == 404) {
          throw ApiException('Recurso não encontrado.');
        } else if (statusCode == 500) {
          throw ApiException('Erro interno do servidor.');
        } else {
          throw ApiException('Erro do servidor: $statusCode');
        }
      case DioExceptionType.cancel:
        throw ApiException('Requisição cancelada.');
      case DioExceptionType.connectionError:
        throw ApiException('Erro de conexão. Verifique sua internet.');
      default:
        throw ApiException('Erro desconhecido: ${error.message}');
    }
  }

  // Métodos para Contents
  Future<List<Content>> getContents({
    String? discipline,
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (discipline != null) queryParams['discipline'] = discipline;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final response = await _dio.get('/contents', queryParameters: queryParams);
      
      final List<dynamic> data = response.data['data'] ?? [];
      return data.map((json) => Content.fromJson(json)).toList();
    } catch (e) {
      throw ApiException('Erro ao buscar conteúdos: $e');
    }
  }

  Future<Content> getContent(String id) async {
    try {
      final response = await _dio.get('/contents/$id');
      return Content.fromJson(response.data);
    } catch (e) {
      throw ApiException('Erro ao buscar conteúdo: $e');
    }
  }

  Future<Content> createContent(Content content) async {
    try {
      final response = await _dio.post('/contents', data: content.toJson());
      return Content.fromJson(response.data);
    } catch (e) {
      throw ApiException('Erro ao criar conteúdo: $e');
    }
  }

  Future<Content> updateContent(String id, Content content) async {
    try {
      final response = await _dio.put('/contents/$id', data: content.toJson());
      return Content.fromJson(response.data);
    } catch (e) {
      throw ApiException('Erro ao atualizar conteúdo: $e');
    }
  }

  Future<void> deleteContent(String id) async {
    try {
      await _dio.delete('/contents/$id');
    } catch (e) {
      throw ApiException('Erro ao excluir conteúdo: $e');
    }
  }

  Future<void> likeContent(String id, String userName) async {
    try {
      await _dio.post('/contents/$id/like', data: {'userName': userName});
    } catch (e) {
      throw ApiException('Erro ao curtir conteúdo: $e');
    }
  }

  Future<void> unlikeContent(String id, String userName) async {
    try {
      await _dio.delete('/contents/$id/like', data: {'userName': userName});
    } catch (e) {
      throw ApiException('Erro ao descurtir conteúdo: $e');
    }
  }

  Future<Comment> addComment(String contentId, Comment comment) async {
    try {
      final response = await _dio.post(
        '/contents/$contentId/comments',
        data: comment.toJson(),
      );
      return Comment.fromJson(response.data);
    } catch (e) {
      throw ApiException('Erro ao adicionar comentário: $e');
    }
  }

  // Upload de arquivos
  Future<String> uploadFile(String filePath, String fileName) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post('/upload', data: formData);
      return response.data['fileUrl'];
    } catch (e) {
      throw ApiException('Erro ao fazer upload do arquivo: $e');
    }
  }

  // Métodos para Disciplines
  Future<List<Discipline>> getDisciplines() async {
    try {
      final response = await _dio.get('/disciplines');
      final List<dynamic> data = response.data['data'] ?? [];
      return data.map((json) => Discipline.fromJson(json)).toList();
    } catch (e) {
      throw ApiException('Erro ao buscar disciplinas: $e');
    }
  }

  // Métodos para Moderadores
  Future<bool> isModerator(String userName) async {
    try {
      final response = await _dio.get('/moderators/$userName');
      return response.data['isModerator'] ?? false;
    } catch (e) {
      return false; // Se não conseguir verificar, assume que não é moderador
    }
  }

  // Métodos para Estatísticas
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final response = await _dio.get('/statistics');
      return response.data;
    } catch (e) {
      throw ApiException('Erro ao buscar estatísticas: $e');
    }
  }

  // Métodos para Sincronização
  Future<List<Content>> syncContents(DateTime lastSync) async {
    try {
      final response = await _dio.get('/contents/sync', queryParameters: {
        'lastSync': lastSync.toIso8601String(),
      });
      
      final List<dynamic> data = response.data['data'] ?? [];
      return data.map((json) => Content.fromJson(json)).toList();
    } catch (e) {
      throw ApiException('Erro ao sincronizar conteúdos: $e');
    }
  }

  Future<void> syncPendingActions(List<PendingAction> actions) async {
    try {
      final data = actions.map((action) => action.toJson()).toList();
      await _dio.post('/sync/actions', data: {'actions': data});
    } catch (e) {
      throw ApiException('Erro ao sincronizar ações pendentes: $e');
    }
  }

  // Método para verificar conectividade
  Future<bool> checkConnectivity() async {
    try {
      await _dio.get('/health', options: Options(
        receiveTimeout: const Duration(seconds: 5),
      ));
      return true;
    } catch (e) {
      return false;
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}
