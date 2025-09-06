import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_provider.dart';
import '../models/content.dart';
import '../models/discipline.dart';
import '../services/file_service.dart';

class CreateContentScreen extends StatefulWidget {
  final Content? content;

  const CreateContentScreen({super.key, this.content});

  @override
  State<CreateContentScreen> createState() => _CreateContentScreenState();
}

class _CreateContentScreenState extends State<CreateContentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String? _selectedDiscipline;
  String? _selectedFilePath;
  String? _selectedFileName;
  String? _selectedFileType;
  int? _selectedFileSize;
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.content != null) {
      _titleController.text = widget.content!.title;
      _descriptionController.text = widget.content!.description;
      _selectedDiscipline = widget.content!.discipline;
      _selectedFilePath = widget.content!.localFilePath;
      _selectedFileName = widget.content!.fileName;
      _selectedFileType = widget.content!.fileType;
      _selectedFileSize = widget.content!.fileSize;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.content != null ? 'Editar Conteúdo' : 'Novo Conteúdo'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _canSave() ? _saveContent : null,
              child: const Text('Salvar'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitleField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
              const SizedBox(height: 16),
              _buildDisciplineSelector(),
              const SizedBox(height: 16),
              _buildFileSelector(),
              if (_selectedFilePath != null) ...[
                const SizedBox(height: 16),
                _buildFileInfo(),
              ],
              const SizedBox(height: 32),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: const InputDecoration(
        labelText: 'Título *',
        hintText: 'Digite o título do conteúdo',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Título é obrigatório';
        }
        if (value.trim().length < 3) {
          return 'Título deve ter pelo menos 3 caracteres';
        }
        return null;
      },
      maxLength: 100,
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: const InputDecoration(
        labelText: 'Descrição *',
        hintText: 'Descreva o conteúdo',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Descrição é obrigatória';
        }
        if (value.trim().length < 10) {
          return 'Descrição deve ter pelo menos 10 caracteres';
        }
        return null;
      },
      maxLines: 4,
      maxLength: 500,
    );
  }

  Widget _buildDisciplineSelector() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<String>(
          value: _selectedDiscipline,
          decoration: const InputDecoration(
            labelText: 'Disciplina *',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Selecione uma disciplina';
            }
            return null;
          },
          items: provider.disciplines.map((discipline) {
            return DropdownMenuItem<String>(
              value: discipline.id,
              child: Row(
                children: [
                  Icon(
                    _getDisciplineIcon(discipline.icon),
                    size: 20,
                    color: _getDisciplineColor(discipline.color),
                  ),
                  const SizedBox(width: 8),
                  Text(discipline.displayName),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedDiscipline = value;
            });
          },
        );
      },
    );
  }

  Widget _buildFileSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.attach_file),
                const SizedBox(width: 8),
                Text(
                  'Arquivo (Opcional)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Adicione um arquivo para enriquecer seu conteúdo (PDF, imagens, vídeos, etc.)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectFile,
                    icon: const Icon(Icons.add),
                    label: const Text('Selecionar Arquivo'),
                  ),
                ),
                if (_selectedFilePath != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _removeFile,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text('Remover', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileInfo() {
    if (_selectedFilePath == null) return const SizedBox.shrink();

    final fileService = FileService.instance;
    final fileIcon = _selectedFileType != null 
        ? fileService.getFileIcon(_selectedFileType!)
        : 'insert_drive_file';

    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _getFileIcon(fileIcon),
              color: Colors.green[700],
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedFileName ?? 'Arquivo',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_selectedFileSize != null)
                    Text(
                      fileService.formatFileSize(_selectedFileSize!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.check_circle,
              color: Colors.green[700],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _canSave() && !_isLoading ? _saveContent : null,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(widget.content != null ? 'Atualizar Conteúdo' : 'Criar Conteúdo'),
      ),
    );
  }

  bool _canSave() {
    return _titleController.text.trim().isNotEmpty &&
           _descriptionController.text.trim().isNotEmpty &&
           _selectedDiscipline != null;
  }

  Future<void> _selectFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          setState(() {
            _selectedFilePath = file.path;
            _selectedFileName = file.name;
            _selectedFileType = file.extension;
            _selectedFileSize = file.size;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao selecionar arquivo: $e')),
        );
      }
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFilePath = null;
      _selectedFileName = null;
      _selectedFileType = null;
      _selectedFileSize = null;
    });
  }

  Future<void> _saveContent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);

      if (widget.content != null) {
        // Editar conteúdo existente
        final updatedContent = widget.content!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          discipline: _selectedDiscipline!,
          fileName: _selectedFileName,
          fileType: _selectedFileType,
          fileSize: _selectedFileSize,
          localFilePath: _selectedFilePath,
          updatedAt: DateTime.now(),
        );

        await provider.updateContent(updatedContent);
      } else {
        // Criar novo conteúdo
        await provider.createContent(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          discipline: _selectedDiscipline!,
          filePath: _selectedFilePath,
          fileName: _selectedFileName,
          fileType: _selectedFileType,
          fileSize: _selectedFileSize,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.content != null 
                  ? 'Conteúdo atualizado com sucesso!' 
                  : 'Conteúdo criado com sucesso!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar conteúdo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _getDisciplineColor(String colorHex) {
    try {
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.blue;
    }
  }

  IconData _getDisciplineIcon(String iconName) {
    switch (iconName) {
      case 'calculate':
        return Icons.calculate;
      case 'book':
        return Icons.book;
      case 'science':
        return Icons.science;
      case 'history_edu':
        return Icons.history_edu;
      case 'public':
        return Icons.public;
      case 'speed':
        return Icons.speed;
      case 'biotech':
        return Icons.biotech;
      case 'eco':
        return Icons.eco;
      case 'language':
        return Icons.language;
      case 'psychology':
        return Icons.psychology;
      case 'groups':
        return Icons.groups;
      case 'palette':
        return Icons.palette;
      case 'sports':
        return Icons.sports;
      case 'category':
        return Icons.category;
      default:
        return Icons.school;
    }
  }

  IconData _getFileIcon(String iconName) {
    switch (iconName) {
      case 'picture_as_pdf':
        return Icons.picture_as_pdf;
      case 'description':
        return Icons.description;
      case 'table_chart':
        return Icons.table_chart;
      case 'slideshow':
        return Icons.slideshow;
      case 'text_snippet':
        return Icons.text_snippet;
      case 'image':
        return Icons.image;
      case 'video_file':
        return Icons.video_file;
      case 'audio_file':
        return Icons.audio_file;
      default:
        return Icons.insert_drive_file;
    }
  }
}
