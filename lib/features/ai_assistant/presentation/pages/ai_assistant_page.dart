import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_config.dart';
import '../../../../providers/app_providers.dart';
import '../../../../services/gemini_ai_service.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_shadows.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_dialogs.dart';

class AiAssistantPage extends ConsumerStatefulWidget {
  const AiAssistantPage({super.key, this.initialPrompt});

  final String? initialPrompt;

  @override
  ConsumerState<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends ConsumerState<AiAssistantPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<AiChatMessage> _messages = [];
  bool _isSending = false;
  bool _hasApiKey = AppConfig.geminiApiKey.trim().isNotEmpty;

  static const _quickPrompts = [
    'Apa pertolongan pertama saat demam ringan?',
    'Bagaimana aturan minum obat sesudah makan yang benar?',
    'Tips mengatasi stres dan kurang tidur saat kuliah',
    'Poli apa saja yang tersedia di Klinik UAD?',
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _messages.add(
      AiChatMessage(
        text:
            'Halo ${user.firstName}! Saya Asisten AI Kesehatan Klinik UAD berbasis Gemini. Ada keluhan kesehatan, pertanyaan obat, atau tips hidup sehat yang ingin Anda tanyakan hari ini?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
    _initKeyAndPrompt();
  }

  Future<void> _initKeyAndPrompt() async {
    final hasKey = await ref.read(geminiAiServiceProvider).hasApiKey();
    if (!mounted) return;
    setState(() => _hasApiKey = hasKey);

    final initial = widget.initialPrompt?.trim();
    if (initial != null && initial.isNotEmpty) {
      if (hasKey) {
        await _sendMessage(initial);
      } else {
        _inputController.text = initial;
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? customText]) async {
    if (_isSending) return;
    final text = (customText ?? _inputController.text).trim();
    if (text.isEmpty) return;

    if (customText == null) {
      _inputController.clear();
    }

    final historySnapshot = List<AiChatMessage>.from(_messages);
    setState(() {
      _messages.add(
        AiChatMessage(text: text, isUser: true, timestamp: DateTime.now()),
      );
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final user = ref.read(currentUserProvider);
      final reply = await ref
          .read(geminiAiServiceProvider)
          .sendMessage(
            prompt: text,
            history: historySnapshot,
            userFirstName: user.firstName,
          );
      if (!mounted) return;
      setState(() {
        _messages.add(
          AiChatMessage(text: reply, isUser: false, timestamp: DateTime.now()),
        );
      });
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          AiChatMessage(
            text: e.message,
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          AiChatMessage(
            text:
                'Maaf, terjadi gangguan saat memproses pertanyaan Anda. Silakan coba kembali.',
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
        _scrollToBottom();
      }
    }
  }

  void _resetChat() {
    final user = ref.read(currentUserProvider);
    setState(() {
      _messages
        ..clear()
        ..add(
          AiChatMessage(
            text:
                'Percakapan baru dimulai. Halo ${user.firstName}, silakan tanyakan informasi kesehatan atau layanan Klinik UAD kepada saya.',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
    });
  }

  Future<void> _showApiKeySheet() async {
    final service = ref.read(geminiAiServiceProvider);
    final currentKey = await service.getApiKey();
    if (!mounted) return;

    final keyController = TextEditingController(text: currentKey);
    bool obscure = true;

    AppBottomSheet.show(
      context: context,
      title: 'Pengaturan Gemini API Key',
      subtitle:
          'Tempel API Key dari Google AI Studio (aistudio.google.com) atau atur di lib/core/app_config.dart',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: keyController,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Gemini API Key',
                  hintText: 'AIzaSy...',
                  prefixIcon: const Icon(Icons.vpn_key_rounded),
                  suffixIcon: IconButton(
                    onPressed: () => setModalState(() => obscure = !obscure),
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'API Key disimpan terenkripsi di penyimpanan aman perangkat (FlutterSecureStorage). Model aktif: ${AppConfig.geminiModel}.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      action: Row(
        children: [
          if (currentKey.isNotEmpty) ...[
            Expanded(
              child: AppOutlinedButton(
                text: 'Hapus',
                height: 46,
                onPressed: () async {
                  await service.clearSavedApiKey();
                  final stillHas = await service.hasApiKey();
                  if (!mounted) return;
                  setState(() => _hasApiKey = stillHas);
                  Navigator.pop(context);
                  AppSnackBar.showInfo(
                    context,
                    'API Key tersimpan di perangkat telah dihapus',
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            flex: 2,
            child: AppPrimaryButton(
              text: 'Simpan API Key',
              icon: Icons.check_circle_outline_rounded,
              height: 46,
              onPressed: () async {
                final val = keyController.text.trim();
                if (val.isEmpty) {
                  AppSnackBar.showError(
                    context,
                    'Masukkan Gemini API Key terlebih dahulu',
                  );
                  return;
                }
                await service.saveApiKey(val);
                if (!mounted) return;
                setState(() => _hasApiKey = true);
                Navigator.pop(context);
                AppSnackBar.showSuccess(
                  context,
                  'Gemini API Key berhasil disimpan! Silakan mulai tanya jawab.',
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D5B66), Color(0xFF1F7A4D)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Asisten AI Klinik UAD',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: _hasApiKey
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _hasApiKey
                            ? 'Gemini AI Siap Membantu'
                            : 'Gemini API Key belum diatur',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showApiKeySheet,
            tooltip: 'Atur Gemini API Key',
            icon: Icon(
              Icons.vpn_key_outlined,
              color: _hasApiKey ? AppColors.primary : AppColors.warning,
            ),
          ),
          IconButton(
            onPressed: _resetChat,
            tooltip: 'Percakapan Baru',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Edukasi Medis Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            color: AppColors.primaryContainer.withAlpha(150),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.primaryDark,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Jawaban AI bersifat edukasi awal & bukan pengganti diagnosis dokter Klinik UAD.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Banner peringatan jika API Key belum ditempel
          if (!_hasApiKey)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warningContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.warning.withAlpha(110)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.vpn_key_rounded,
                    color: Color(0xFFB45309),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tempel Gemini API Key Anda',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF92400E),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tempel langsung di sini atau pada lib/core/app_config.dart untuk mengaktifkan tanya jawab AI.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF92400E),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _showApiKeySheet,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Atur',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Daftar Pesan
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              itemCount: _messages.length + (_isSending ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (_isSending && index == _messages.length) {
                  return const _TypingIndicatorBubble();
                }
                final msg = _messages[index];
                return _AiMessageBubble(
                  message: msg,
                  timeLabel: _formatTime(msg.timestamp),
                  onCopy: () {
                    Clipboard.setData(ClipboardData(text: msg.text));
                    AppSnackBar.showInfo(context, 'Jawaban disalin ke papan klip');
                  },
                );
              },
            ),
          ),

          // Saran Pertanyaan Cepat
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickPrompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final prompt = _quickPrompts[index];
                return ActionChip(
                  avatar: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    prompt,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onPressed: _isSending ? null : () => _sendMessage(prompt),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Kolom Input Pesan
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _inputController,
                        minLines: 1,
                        maxLines: 3,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Tulis pertanyaan kesehatan Anda...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.primaryGlow,
                    ),
                    child: IconButton(
                      onPressed: _isSending ? null : () => _sendMessage(),
                      tooltip: 'Kirim Pertanyaan',
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiMessageBubble extends StatelessWidget {
  const _AiMessageBubble({
    required this.message,
    required this.timeLabel,
    required this.onCopy,
  });

  final AiChatMessage message;
  final String timeLabel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          gradient: isUser ? AppColors.primaryGradient : null,
          color: isUser
              ? null
              : (message.isError ? AppColors.dangerContainer : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser
              ? null
              : Border.all(
                  color: message.isError
                      ? AppColors.danger.withAlpha(80)
                      : AppColors.borderLight,
                ),
          boxShadow: AppShadows.subtle,
        ),
        child: Column(
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    message.isError
                        ? Icons.error_outline_rounded
                        : Icons.auto_awesome_rounded,
                    size: 14,
                    color: message.isError
                        ? AppColors.danger
                        : AppColors.primary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    message.isError ? 'Perhatian' : 'Asisten AI Gemini',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: message.isError
                          ? AppColors.danger
                          : AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            SelectableText(
              message.text,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: isUser
                    ? Colors.white
                    : (message.isError
                          ? AppColors.danger
                          : AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: isUser ? Colors.white70 : AppColors.textTertiary,
                  ),
                ),
                if (!isUser && !message.isError) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: onCopy,
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.copy_rounded,
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Salin',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: AppShadows.subtle,
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Asisten AI sedang mengetik...',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
