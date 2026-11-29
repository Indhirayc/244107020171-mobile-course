import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/note.dart';
import '../providers/notes_providers.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          message: '$error',
          onRetry: () => ref.invalidate(notesProvider),
        ),
        data: (notes) => notes.isEmpty
            ? const Center(child: Text('Belum ada catatan.'))
            : NotesList(notes: notes),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('notes-fab'),
        onPressed: () => _showAddNoteDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddNoteDialog(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tambah Catatan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('note-title-field'),
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  hintText: 'Masukkan judul catatan',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('note-body-field'),
                controller: bodyController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Isi Catatan',
                  hintText: 'Masukkan isi catatan',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              key: const Key('cancel-note-button'),
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              key: const Key('save-note-button'),
              onPressed: () async {
                final result = await ref
                    .read(addNoteProvider)
                    .call(
                      title: titleController.text,
                      body: bodyController.text,
                    );

                if (!dialogContext.mounted) return;

                if (result.failure != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result.failure!.message)),
                  );
                  return;
                }

                Navigator.pop(dialogContext);
                ref.invalidate(notesProvider);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Catatan berhasil ditambahkan.'),
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    bodyController.dispose();
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          ElevatedButton(
            key: const Key('notes-retry-button'),
            onPressed: onRetry,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class NotesList extends StatefulWidget {
  const NotesList({super.key, required this.notes});

  final List<Note> notes;

  @override
  State<NotesList> createState() => _NotesListState();
}

class _NotesListState extends State<NotesList> {
  static const _pageSize = 20;
  late final ScrollController _scrollController;
  late int _visibleCount;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.notes.length < _pageSize
        ? widget.notes.length
        : _pageSize;
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant NotesList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notes.length != widget.notes.length) {
      _visibleCount = widget.notes.length < _pageSize
          ? widget.notes.length
          : (_visibleCount < _pageSize ? _pageSize : _visibleCount)
                .clamp(0, widget.notes.length);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200 &&
        _visibleCount < widget.notes.length) {
      setState(() {
        _visibleCount = (_visibleCount + _pageSize).clamp(
          0,
          widget.notes.length,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = _visibleCount < widget.notes.length;

    return ListView.builder(
      controller: _scrollController,
      itemCount: _visibleCount + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _visibleCount) {
          return const RepaintBoundary(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          );
        }

        final note = widget.notes[index];
        return RepaintBoundary(
          child: _NoteTile(key: ValueKey(note.id ?? index), note: note),
        );
      },
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
    );
  }
}
