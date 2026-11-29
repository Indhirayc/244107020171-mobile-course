import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/notes/domain/entities/note.dart';
import 'package:campus_notify/features/notes/domain/repositories/note_repository.dart';
import 'package:campus_notify/features/notes/domain/usecases/add_note.dart';
import 'package:campus_notify/features/notes/domain/usecases/get_notes.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({List<Note>? initialNotes, this.failure})
    : _notes = List<Note>.from(initialNotes ?? const []);

  final List<Note> _notes;
  Failure? failure;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    if (failure != null) {
      return (notes: const <Note>[], failure: failure);
    }
    return (notes: List<Note>.unmodifiable(_notes), failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    if (failure != null) {
      return (note: null, failure: failure);
    }

    final created = Note(
      id: _notes.length + 1,
      title: title,
      body: body,
      updatedAt: DateTime(2026, 11, 29),
      dirty: true,
    );
    _notes.insert(0, created);
    return (note: created, failure: null);
  }
}

void main() {
  group('isValidNoteTitle', () {
    test('menerima judul yang berisi teks', () {
      expect(isValidNoteTitle('Jadwal Kuliah Mobile'), isTrue);
      expect(isValidNoteTitle('  Tugas Minggu 12  '), isTrue);
    });

    test('menolak string kosong dan hanya spasi atau newline', () {
      expect(isValidNoteTitle(''), isFalse);
      expect(isValidNoteTitle('   '), isFalse);
      expect(isValidNoteTitle('\n\t '), isFalse);
    });
  });

  group('Notes UseCases dengan FakeNoteRepository', () {
    test(
      'GetNotes dan AddNote bekerja end-to-end tanpa database nyata',
      () async {
        final repo = FakeNoteRepository();
        final addNote = AddNote(repo);
        final getNotes = GetNotes(repo);

        final added = await addNote(
          title: '  Rangkuman Testing  ',
          body: 'Unit, Widget, Integration',
        );
        expect(added.failure, isNull);
        expect(added.note?.title, 'Rangkuman Testing');

        final fetched = await getNotes();
        expect(fetched.failure, isNull);
        expect(fetched.notes, hasLength(1));
        expect(fetched.notes.first.body, 'Unit, Widget, Integration');
      },
    );

    test('meneruskan Failure saat repository gagal', () async {
      final repo = FakeNoteRepository(
        failure: const LocalFailure('Koneksi penyimpanan gagal'),
      );
      final getNotes = GetNotes(repo);

      final result = await getNotes();
      expect(result.notes, isEmpty);
      expect(result.failure, isA<LocalFailure>());
      expect(result.failure?.message, 'Koneksi penyimpanan gagal');
    });
  });
}
