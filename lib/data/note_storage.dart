import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/note.dart';

class NoteStorage {
  NoteStorage({Future<Directory> Function()? directoryProvider})
    : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  static const _notesFileName = 'notes.json';
  static const _imagesDirectoryName = 'note_images';

  final Future<Directory> Function() _directoryProvider;

  Future<List<Note>> loadNotes() async {
    final directory = await _directoryProvider();
    final file = File(
      '${directory.path}${Platform.pathSeparator}$_notesFileName',
    );
    if (!await file.exists()) return [];

    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) {
      throw const FormatException('Notes file must contain a list.');
    }

    return decoded.map((entry) {
      if (entry is! Map) {
        throw const FormatException('Each note must be an object.');
      }
      return Note.fromJson(Map<String, dynamic>.from(entry));
    }).toList();
  }

  Future<Note> saveNote(
    Note note, {
    String? pickedImagePath,
    bool removeImage = false,
  }) async {
    final notes = await loadNotes();
    final previousIndex = notes.indexWhere((saved) => saved.id == note.id);
    final previousNote = previousIndex == -1 ? null : notes[previousIndex];

    String? imagePath = removeImage ? null : note.imagePath;
    String? copiedImagePath;
    if (pickedImagePath != null) {
      copiedImagePath = await _copyImage(pickedImagePath, note.id);
      imagePath = copiedImagePath;
    }

    final savedNote = Note(
      id: note.id,
      title: note.title,
      content: note.content,
      imagePath: imagePath,
    );
    if (previousIndex == -1) {
      notes.insert(0, savedNote);
    } else {
      notes[previousIndex] = savedNote;
    }

    try {
      await _writeNotes(notes);
    } on Exception {
      if (copiedImagePath != null) {
        await File(copiedImagePath).delete();
      }
      rethrow;
    }

    if (previousNote?.imagePath != null &&
        previousNote!.imagePath != savedNote.imagePath) {
      await _deleteStoredImage(previousNote.imagePath!);
    }
    return savedNote;
  }

  Future<void> deleteNote(String id) async {
    final notes = await loadNotes();
    final index = notes.indexWhere((note) => note.id == id);
    if (index == -1) return;

    final deletedNote = notes.removeAt(index);
    await _writeNotes(notes);
    if (deletedNote.imagePath != null) {
      await _deleteStoredImage(deletedNote.imagePath!);
    }
  }

  Future<String> _copyImage(String sourcePath, String noteId) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Selected image no longer exists.', sourcePath);
    }

    final appDirectory = await _directoryProvider();
    final imageDirectory = Directory(
      '${appDirectory.path}${Platform.pathSeparator}$_imagesDirectoryName',
    );
    await imageDirectory.create(recursive: true);

    final extension = _imageExtension(sourcePath);
    final destinationPath =
        '${imageDirectory.path}${Platform.pathSeparator}'
        '${noteId}_${DateTime.now().microsecondsSinceEpoch}$extension';
    await source.copy(destinationPath);
    return destinationPath;
  }

  String _imageExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1) return '.jpg';
    final extension = path.substring(dotIndex);
    return RegExp(r'^\.[a-zA-Z0-9]{1,10}$').hasMatch(extension)
        ? extension
        : '.jpg';
  }

  Future<void> _deleteStoredImage(String imagePath) async {
    final appDirectory = await _directoryProvider();
    final ownedImagesPath =
        '${appDirectory.path}${Platform.pathSeparator}'
        '$_imagesDirectoryName${Platform.pathSeparator}';
    if (!imagePath.startsWith(ownedImagesPath)) return;

    final file = File(imagePath);
    if (await file.exists()) await file.delete();
  }

  Future<void> _writeNotes(List<Note> notes) async {
    final directory = await _directoryProvider();
    final file = File(
      '${directory.path}${Platform.pathSeparator}$_notesFileName',
    );
    await file.writeAsString(
      jsonEncode(notes.map((note) => note.toJson()).toList()),
      flush: true,
    );
  }
}
