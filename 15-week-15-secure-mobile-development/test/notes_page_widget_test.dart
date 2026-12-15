import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/notes/domain/entities/note.dart';
import 'package:campus_notify/features/notes/domain/repositories/note_repository.dart';
import 'package:campus_notify/features/notes/presentation/pages/notes_page.dart';
import 'package:campus_notify/features/notes/presentation/providers/notes_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _WidgetFakeNoteRepository implements NoteRepository {
  _WidgetFakeNoteRepository({List<Note>? initialNotes, this.failure})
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

Widget _buildTestableNotesApp(NoteRepository repository) {
  return ProviderScope(
    overrides: [noteRepositoryProvider.overrideWithValue(repository)],
    child: const MaterialApp(home: NotesPage()),
  );
}

void main() {
  group('NotesPage Widget Tests', () {
    testWidgets('menampilkan pesan kosong saat belum ada catatan', (
      tester,
    ) async {
      final repo = _WidgetFakeNoteRepository();

      await tester.pumpWidget(_buildTestableNotesApp(repo));
      await tester.pumpAndSettle();

      expect(find.text('Catatan'), findsOneWidget);
      expect(find.text('Belum ada catatan.'), findsOneWidget);
    });

    testWidgets(
      'menampilkan error dan berhasil muat ulang saat Coba Lagi ditekan',
      (tester) async {
        final repo = _WidgetFakeNoteRepository(
          failure: const LocalFailure('Gagal memuat catatan'),
        );

        await tester.pumpWidget(_buildTestableNotesApp(repo));
        await tester.pumpAndSettle();

        expect(find.textContaining('Gagal memuat catatan'), findsOneWidget);
        expect(find.byKey(const Key('notes-retry-button')), findsOneWidget);

        // Perbaiki state repository lalu tekan Coba Lagi
        repo.failure = null;
        await repo.addNote(title: 'Catatan Pemulihan', body: 'Berhasil dimuat');

        await tester.tap(find.byKey(const Key('notes-retry-button')));
        await tester.pumpAndSettle();

        expect(find.text('Catatan Pemulihan'), findsOneWidget);
      },
    );

    testWidgets('menolak input judul kosong dan menyimpan catatan valid', (
      tester,
    ) async {
      final repo = _WidgetFakeNoteRepository();

      await tester.pumpWidget(_buildTestableNotesApp(repo));
      await tester.pumpAndSettle();

      // Buka dialog tambah catatan
      await tester.tap(find.byKey(const Key('notes-fab')));
      await tester.pumpAndSettle();

      // Kasus tepi: input hanya spasi
      await tester.enterText(find.byKey(const Key('note-title-field')), '   ');
      await tester.tap(find.byKey(const Key('save-note-button')));
      await tester.pumpAndSettle();

      expect(find.text('Judul catatan tidak boleh kosong'), findsOneWidget);
      expect(find.text('Tambah Catatan'), findsOneWidget);

      // Input valid
      await tester.enterText(
        find.byKey(const Key('note-title-field')),
        'Tugas Minggu 12',
      );
      await tester.enterText(
        find.byKey(const Key('note-body-field')),
        'Menulis unit, widget, dan integration test',
      );
      await tester.tap(find.byKey(const Key('save-note-button')));
      await tester.pumpAndSettle();

      expect(find.text('Tugas Minggu 12'), findsOneWidget);
      expect(
        find.text('Menulis unit, widget, dan integration test'),
        findsOneWidget,
      );
    });
  });
}
