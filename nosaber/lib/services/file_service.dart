import 'dart:io';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:file_picker/file_picker.dart';
import '../models/content.dart';

class FileService {
  static FileService? _instance;
  static FileService get instance => _instance ??= FileService._();
  
  FileService._();

  String? _downloadsDirectory;

  Future<void> initialize() async {
    await _initializeDownloadsDirectory();
    await _initializeDownloader();
  }

  Future<void> _initializeDownloadsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    _downloadsDirectory = '${directory.path}/downloads';
    
    final downloadsDir = Directory(_downloadsDirectory!);
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
  }

  Future<void> _initializeDownloader() async {
    await FlutterDownloader.initialize(
      debug: false,
      ignoreSsl: true,
    );
  }

  // Métodos para seleção de arquivos
  Future<FilePickerResult?> pickFile({
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        dialogTitle: dialogTitle,
        allowMultiple: false,
      );
      return result;
    } catch (e) {
      throw FileServiceException('Erro ao selecionar arquivo: $e');
    }
  }

  Future<List<FilePickerResult>> pickMultipleFiles({
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
        dialogTitle: dialogTitle,
        allowMultiple: true,
      );
      return result?.files ?? [];
    } catch (e) {
      throw FileServiceException('Erro ao selecionar arquivos: $e');
    }
  }

  // Métodos para download
  Future<String> downloadFile({
    required String url,
    required String fileName,
    Function(double)? onProgress,
  }) async {
    try {
      if (_downloadsDirectory == null) {
        await _initializeDownloadsDirectory();
      }

      final taskId = await FlutterDownloader.enqueue(
        url: url,
        savedDir: _downloadsDirectory!,
        fileName: fileName,
        showNotification: true,
        openFileFromNotification: true,
      );

      if (taskId == null) {
        throw FileServiceException('Falha ao iniciar download');
      }

      // Aguardar conclusão do download
      return await _waitForDownloadCompletion(taskId, onProgress);
    } catch (e) {
      throw FileServiceException('Erro no download: $e');
    }
  }

  Future<String> _waitForDownloadCompletion(
    String taskId,
    Function(double)? onProgress,
  ) async {
    final completer = Completer<String>();
    
    // Listener para progresso
    FlutterDownloader.registerCallback((id, status, progress) {
      if (id == taskId) {
        onProgress?.call(progress.toDouble());
        
        if (status == DownloadTaskStatus.complete) {
          final filePath = '$_downloadsDirectory/$taskId';
          completer.complete(filePath);
        } else if (status == DownloadTaskStatus.failed) {
          completer.completeError(FileServiceException('Download falhou'));
        }
      }
    });

    return completer.future;
  }

  // Métodos para gerenciamento de arquivos locais
  Future<String> saveFileLocally(File file, String fileName) async {
    try {
      if (_downloadsDirectory == null) {
        await _initializeDownloadsDirectory();
      }

      final localPath = '$_downloadsDirectory/$fileName';
      final localFile = File(localPath);
      
      await file.copy(localPath);
      return localPath;
    } catch (e) {
      throw FileServiceException('Erro ao salvar arquivo localmente: $e');
    }
  }

  Future<bool> deleteLocalFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<String> getFileExtension(String filePath) {
    return Future.value(filePath.split('.').last.toLowerCase());
  }

  Future<String> getFileName(String filePath) {
    return Future.value(filePath.split('/').last);
  }

  // Métodos para obter informações de arquivo
  String getFileTypeFromExtension(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
      case 'docx':
        return 'application/msword';
      case 'xls':
      case 'xlsx':
        return 'application/vnd.ms-excel';
      case 'ppt':
      case 'pptx':
        return 'application/vnd.ms-powerpoint';
      case 'txt':
        return 'text/plain';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'mp4':
        return 'video/mp4';
      case 'avi':
        return 'video/avi';
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      default:
        return 'application/octet-stream';
    }
  }

  String getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'picture_as_pdf';
      case 'doc':
      case 'docx':
        return 'description';
      case 'xls':
      case 'xlsx':
        return 'table_chart';
      case 'ppt':
      case 'pptx':
        return 'slideshow';
      case 'txt':
        return 'text_snippet';
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return 'image';
      case 'mp4':
      case 'avi':
        return 'video_file';
      case 'mp3':
      case 'wav':
        return 'audio_file';
      default:
        return 'insert_drive_file';
    }
  }

  // Métodos para permissões
  Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status == PermissionStatus.granted;
  }

  Future<bool> hasStoragePermission() async {
    final status = await Permission.storage.status;
    return status == PermissionStatus.granted;
  }

  // Métodos para limpeza
  Future<void> clearDownloads() async {
    try {
      if (_downloadsDirectory != null) {
        final directory = Directory(_downloadsDirectory!);
        if (await directory.exists()) {
          await directory.delete(recursive: true);
          await directory.create(recursive: true);
        }
      }
    } catch (e) {
      throw FileServiceException('Erro ao limpar downloads: $e');
    }
  }

  Future<List<String>> getDownloadedFiles() async {
    try {
      if (_downloadsDirectory == null) {
        await _initializeDownloadsDirectory();
      }

      final directory = Directory(_downloadsDirectory!);
      if (!await directory.exists()) {
        return [];
      }

      final files = await directory.list().toList();
      return files
          .where((file) => file is File)
          .map((file) => file.path)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Métodos para estatísticas
  Future<Map<String, dynamic>> getStorageInfo() async {
    try {
      if (_downloadsDirectory == null) {
        await _initializeDownloadsDirectory();
      }

      final directory = Directory(_downloadsDirectory!);
      if (!await directory.exists()) {
        return {
          'totalFiles': 0,
          'totalSize': 0,
          'availableSpace': 0,
        };
      }

      final files = await directory.list().toList();
      int totalSize = 0;
      int totalFiles = 0;

      for (final file in files) {
        if (file is File) {
          totalSize += await file.length();
          totalFiles++;
        }
      }

      return {
        'totalFiles': totalFiles,
        'totalSize': totalSize,
        'availableSpace': await _getAvailableSpace(),
      };
    } catch (e) {
      return {
        'totalFiles': 0,
        'totalSize': 0,
        'availableSpace': 0,
      };
    }
  }

  Future<int> _getAvailableSpace() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final stat = await directory.stat();
      return stat.size;
    } catch (e) {
      return 0;
    }
  }

  // Métodos para validação
  bool isValidFileType(String extension, List<String> allowedTypes) {
    return allowedTypes.contains(extension.toLowerCase());
  }

  bool isValidFileSize(int fileSize, int maxSizeInMB) {
    final maxSizeInBytes = maxSizeInMB * 1024 * 1024;
    return fileSize <= maxSizeInBytes;
  }

  // Métodos para formatação
  String formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }
}

class FileServiceException implements Exception {
  final String message;
  FileServiceException(this.message);

  @override
  String toString() => 'FileServiceException: $message';
}
