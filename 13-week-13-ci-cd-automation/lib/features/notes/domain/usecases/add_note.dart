import '../../../../core/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

/// Returns true when [value] contains non-whitespace characters.
bool isValidNoteTitle(String value) => value.trim().isNotEmpty;

class AddNote {
  const AddNote(this._repository);

  final NoteRepository _repository;

  Future<({Note? note, Failure? failure})> call({
    required String title,
    String body = '',
  }) {
    if (!isValidNoteTitle(title)) {
      return Future.value((
        note: null,
        failure: const LocalFailure('Judul catatan tidak boleh kosong'),
      ));
    }

    return _repository.addNote(title: title.trim(), body: body);
  }
}
