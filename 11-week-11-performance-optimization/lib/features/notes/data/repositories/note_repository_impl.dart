import 'package:sqflite/sqflite.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({
    required Future<Database> Function() openDb,
    Duration cacheTtl = const Duration(seconds: 30),
  }) : _openDb = openDb, // ignore: prefer_initializing_formals
       _cacheTtl = cacheTtl; // ignore: prefer_initializing_formals

  final Future<Database> Function() _openDb;
  final Duration _cacheTtl;

  List<Note>? _cachedNotes;
  DateTime? _cacheTimestamp;

  bool get _hasValidCache {
    if (_cachedNotes == null || _cacheTimestamp == null) return false;
    return DateTime.now().difference(_cacheTimestamp!) < _cacheTtl;
  }

  /// Invalidates the in-memory notes cache so the next fetch reads from SQLite.
  void invalidateCache() {
    _cachedNotes = null;
    _cacheTimestamp = null;
  }

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    if (_hasValidCache) {
      return (notes: List<Note>.unmodifiable(_cachedNotes!), failure: null);
    }

    try {
      final db = await _openDb();

      final rows = await db.query('notes', orderBy: 'updated_at DESC');

      final notes = rows
          .map((row) => NoteModel.fromMap(row).toEntity())
          .toList(growable: false);

      _cachedNotes = notes;
      _cacheTimestamp = DateTime.now();

      return (notes: notes, failure: null);
    } catch (e) {
      if (_cachedNotes != null) {
        return (notes: List<Note>.unmodifiable(_cachedNotes!), failure: null);
      }
      return (
        notes: const <Note>[],
        failure: LocalFailure('Gagal membaca catatan: $e'),
      );
    }
  }

  /// Fetches a single page of notes from SQLite using LIMIT/OFFSET pagination.
  Future<({List<Note> notes, Failure? failure})> fetchNotesPage({
    required int page,
    int pageSize = 20,
  }) async {
    try {
      final db = await _openDb();
      final offset = (page < 1 ? 0 : page - 1) * pageSize;

      final rows = await db.query(
        'notes',
        orderBy: 'updated_at DESC',
        limit: pageSize,
        offset: offset,
      );

      final notes = rows
          .map((row) => NoteModel.fromMap(row).toEntity())
          .toList(growable: false);

      return (notes: notes, failure: null);
    } catch (e) {
      return (
        notes: const <Note>[],
        failure: LocalFailure('Gagal membaca halaman catatan: $e'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    try {
      final db = await _openDb();
      final now = DateTime.now();
      final trimmedTitle = title.trim();

      final id = await db.insert(
        'notes',
        NoteModel(
          title: trimmedTitle,
          body: body,
          updatedAt: now,
          dirty: true,
        ).toMap(),
      );

      final created = Note(
        id: id,
        title: trimmedTitle,
        body: body,
        updatedAt: now,
        dirty: true,
      );

      if (_cachedNotes != null) {
        _cachedNotes = [created, ..._cachedNotes!];
        _cacheTimestamp = now;
      }

      return (note: created, failure: null);
    } catch (e) {
      return (note: null, failure: LocalFailure('Gagal menyimpan catatan: $e'));
    }
  }
}
