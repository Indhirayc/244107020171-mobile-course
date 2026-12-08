import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/ai_providers.dart';
import 'api_key_dialog.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  late final TextEditingController _textController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    await ref.read(chatProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  void _showFallbackDialog(String error) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_off, color: Colors.orange),
            SizedBox(width: 8),
            Text('Layanan AI Sibuk'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(error),
            const SizedBox(height: 12),
            const Text(
              'Saran mitigasi fallback:\n'
              '• Periksa kembali koneksi internet Anda\n'
              '• Periksa apakah Gemini API Key valid\n'
              '• Gunakan menu pengumuman lokal / offline notes untuk sementara.',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
          FilledButton.tonal(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ApiKeyDialog.show(context);
            },
            child: const Text('Cek API Key'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listener to auto scroll on new message or show fallback dialog on error.
    ref.listen(chatProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
      if (next.errorMessage != null && previous?.errorMessage == null) {
        _showFallbackDialog(next.errorMessage!);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy_outlined),
            SizedBox(width: 8),
            Text('Asisten AI Kampus'),
          ],
        ),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final hasApiKey = ref.watch(
                chatProvider.select((s) => s.hasApiKey),
              );
              return IconButton(
                tooltip: 'Pengaturan API Key',
                icon: Badge(
                  isLabelVisible: !hasApiKey,
                  backgroundColor: Colors.amber,
                  child: child!,
                ),
                onPressed: () => ApiKeyDialog.show(context),
              );
            },
            child: const Icon(Icons.vpn_key_outlined),
          ),
          IconButton(
            tooltip: 'Bersihkan Riwayat',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              ref.read(chatProvider.notifier).clearHistory();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Consumer(
            builder: (context, ref, child) {
              final hasApiKey = ref.watch(
                chatProvider.select((s) => s.hasApiKey),
              );
              if (hasApiKey) return const SizedBox.shrink();
              return child!;
            },
            child: MaterialBanner(
              backgroundColor: Colors.amber.shade50,
              leading: const Icon(Icons.info_outline, color: Colors.amber),
              content: const Text(
                'Gemini API Key belum diatur. Ketuk tombol kunci di atas untuk menghubungkan asisten.',
                style: TextStyle(fontSize: 12),
              ),
              actions: [
                TextButton(
                  onPressed: () => ApiKeyDialog.show(context),
                  child: const Text('Atur Sekarang'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final messages = ref.watch(
                  chatProvider.select((s) => s.messages),
                );
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return RepaintBoundary(
                      child: _ChatMessageBubble(
                        key: ValueKey(message.id),
                        message: message,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Consumer(
            builder: (context, ref, child) {
              final isLoading = ref.watch(
                chatProvider.select((s) => s.isLoading),
              );
              if (!isLoading) return const SizedBox.shrink();
              return child!;
            },
            child: const _TypingIndicator(),
          ),
          const Divider(height: 1),
          Consumer(
            builder: (context, ref, _) {
              final isLoading = ref.watch(
                chatProvider.select((s) => s.isLoading),
              );
              return _ChatInputBar(
                controller: _textController,
                isLoading: isLoading,
                onSend: _handleSend,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text(
              'Asisten AI sedang mengetik...',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: message.isError
                  ? Colors.red.shade100
                  : Colors.indigo.shade100,
              child: Icon(
                message.isError ? Icons.warning : Icons.auto_awesome,
                size: 16,
                color: message.isError ? Colors.red : Colors.indigo,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? colorScheme.primary
                    : (message.isError
                          ? Colors.red.shade50
                          : colorScheme.surfaceContainerHighest),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser
                      ? Colors.white
                      : (message.isError
                            ? Colors.red.shade900
                            : Colors.black87),
                  fontSize: 14,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 14,
              backgroundColor: colorScheme.primaryContainer,
              child: const Icon(Icons.person, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  const _ChatInputBar({
    required this.controller,
    required this.isLoading,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RepaintBoundary(
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: colorScheme.surface,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'Tanyakan sesuatu tentang kampus...',
                    hintStyle: const TextStyle(fontSize: 13),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: isLoading ? null : onSend,
                icon: const Icon(Icons.send, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
