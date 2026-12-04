import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/note_storage.dart';
import '../../models/note.dart';

class NoteEditorPage extends StatefulWidget {
  const NoteEditorPage({super.key, required this.storage, this.note});

  final NoteStorage storage;
  final Note? note;

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  final ImagePicker _imagePicker = ImagePicker();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  String? _selectedImagePath;
  bool _removeImage = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image == null || !mounted) return;
      setState(() {
        _selectedImagePath = image.path;
        _removeImage = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось открыть галерею: $error');
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showMessage('Введите заголовок заметки.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final note = Note(
        id:
            widget.note?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        content: _contentController.text.trim(),
        imagePath: widget.note?.imagePath,
      );
      final savedNote = await widget.storage.saveNote(
        note,
        pickedImagePath: _selectedImagePath,
        removeImage: _removeImage,
      );
      if (!mounted) return;
      Navigator.of(context).pop(savedNote);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('Не удалось сохранить заметку: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = _selectedImagePath ??
        (_removeImage ? null : widget.note?.imagePath);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Новая заметка' : 'Редактирование'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Сохранить'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ImagePickerBox(
              imagePath: imagePath,
              onTap: _pickImage,
              onRemove: imagePath == null
                  ? null
                  : () {
                      setState(() {
                        _selectedImagePath = null;
                        _removeImage = true;
                      });
                    },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Заголовок',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 5,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Текст заметки',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerBox extends StatelessWidget {
  const _ImagePickerBox({
    required this.imagePath,
    required this.onTap,
    required this.onRemove,
  });

  final String? imagePath;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 190,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imagePath != null)
                  Image.file(
                    File(imagePath!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _placeholder(context),
                  )
                else
                  _placeholder(context),
                if (onRemove != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filledTonal(
                      tooltip: 'Убрать изображение',
                      onPressed: onRemove,
                      icon: const Icon(Icons.close),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text(
          'Нажмите, чтобы выбрать изображение',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
