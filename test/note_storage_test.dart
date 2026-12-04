import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lessons3month/data/note_storage.dart';
import 'package:lessons3month/models/note.dart';

void main() {
  late Directory appDirectory;
  late Directory sourceDirectory;
  late NoteStorage storage;

  setUp(() async {
    appDirectory = await Directory.systemTemp.createTemp('notes_app_');
    sourceDirectory = await Directory.systemTemp.createTemp('notes_source_');
    storage = NoteStorage(directoryProvider: () async => appDirectory);
  });

  tearDown(() async {
    await appDirectory.delete(recursive: true);
    await sourceDirectory.delete(recursive: true);
  });

  test('saves notes and keeps their selected image after reload', () async {
    final sourceImage = File('${sourceDirectory.path}/photo.jpg');
    await sourceImage.writeAsBytes([1, 2, 3]);

    final savedNote = await storage.saveNote(
      const Note(id: '1', title: 'Title', content: 'Text'),
      pickedImagePath: sourceImage.path,
    );

    final loadedNotes = await storage.loadNotes();

    expect(loadedNotes, hasLength(1));
    expect(loadedNotes.single.title, 'Title');
    expect(loadedNotes.single.content, 'Text');
    expect(loadedNotes.single.imagePath, savedNote.imagePath);
    expect(await File(savedNote.imagePath!).exists(), isTrue);
  });

  test('updates and deletes a note and its stored image', () async {
    final sourceImage = File('${sourceDirectory.path}/photo.jpg');
    await sourceImage.writeAsBytes([1, 2, 3]);
    final savedNote = await storage.saveNote(
      const Note(id: '1', title: 'Title', content: ''),
      pickedImagePath: sourceImage.path,
    );
    final previousImage = File(savedNote.imagePath!);

    final updatedNote = await storage.saveNote(
      Note(
        id: savedNote.id,
        title: 'Updated',
        content: 'New text',
        imagePath: savedNote.imagePath,
      ),
      removeImage: true,
    );

    expect(updatedNote.imagePath, isNull);
    expect(await previousImage.exists(), isFalse);
    expect((await storage.loadNotes()).single.title, 'Updated');

    await storage.deleteNote(updatedNote.id);
    expect(await storage.loadNotes(), isEmpty);
  });
}
