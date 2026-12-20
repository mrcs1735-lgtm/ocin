import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/chat_knowledge.dart';
import '../models/lesson.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/mascot.dart';

class _Message {
  final String text;
  final bool isUser;
  final List<LessonSource> sources;
  final String? lessonId;

  const _Message({
    required this.text,
    required this.isUser,
    this.sources = const [],
    this.lessonId,
  });
}

class ChatScreen extends StatefulWidget {
  final PreferencesService prefs;
  final VoidCallback onPremium;
  final void Function(String lessonId) onOpenLesson;
  final String? seed;

  const ChatScreen({
    super.key,
    required this.prefs,
    required this.onPremium,
    required this.onOpenLesson,
    this.seed,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    const _Message(
      text:
          'Halo! Aku Ocin 🐹 Yuk tanya apa saja tentang astronomi. '
          'Setiap jawaban aku sertakan sumber ilmiahnya ya.',
      isUser: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.seed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(widget.seed!));
    }
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seed != null && widget.seed != oldWidget.seed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(widget.seed!));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;

    if (!widget.prefs.canChat) {
      widget.onPremium();
      return;
    }

    final answer = answerFor(text);
    setState(() {
      _messages.add(_Message(text: text, isUser: true));
      _messages.add(
        _Message(
          text: answer.answer,
          isUser: false,
          sources: answer.sources,
          lessonId: answer.relatedLessonId,
        ),
      );
    });
    _controller.clear();
    await widget.prefs.registerChat();
    if (mounted) setState(() {});
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.prefs.remainingChats;
    final canChat = widget.prefs.canChat;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: HamsterMascot(size: 40, mood: MascotMood.wink),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ocin', style: TextStyle(fontSize: 17)),
            Text(
              'Panduan belajar astronomi',
              style: TextStyle(fontSize: 11, color: OcinColors.muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang jawaban Ocin',
            onPressed: () => showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Tentang jawaban Ocin'),
                content: const Text(
                  'Versi ini memakai basis pengetahuan lokal yang sudah '
                  'disusun dari sumber ilmiah tepercaya. Jawaban tidak '
                  'terhubung ke internet secara langsung. Nanti bisa '
                  'disambungkan ke layanan AI bila diperlukan.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Mengerti'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: canChat
                  ? OcinColors.mint.withValues(alpha: 0.18)
                  : OcinColors.amber.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.prefs.isPremium
                  ? '✨ Premium aktif — chat tanpa batas'
                  : 'Sisa $remaining chat gratis hari ini',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: OcinColors.ink,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) =>
                  _Bubble(message: _messages[index], screen: this),
            ),
          ),
          if (_messages.length <= 3)
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: chatSuggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => ActionChip(
                  label: Text(
                    chatSuggestions[index],
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  onPressed: () => _send(chatSuggestions[index]),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          _Composer(
            controller: _controller,
            canChat: canChat,
            onSend: () => _send(),
            onPremium: widget.onPremium,
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _Message message;
  final _ChatScreenState screen;

  const _Bubble({required this.message, required this.screen});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: EdgeInsets.only(
        bottom: 12,
        left: isUser ? 60 : 0,
        right: isUser ? 0 : 50,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: HamsterMascot(size: 30),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: isUser ? OcinColors.indigo : OcinColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 5),
                  bottomRight: Radius.circular(isUser ? 5 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: OcinColors.navy.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: isUser ? Colors.white : OcinColors.ink,
                    ),
                  ),
                  if (message.sources.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: OcinColors.line),
                    const SizedBox(height: 8),
                    const Text(
                      'Sumber:',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: OcinColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...message.sources.map(
                      (source) => InkWell(
                        onTap: () => _launch(source.url),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.link,
                                size: 12,
                                color: OcinColors.indigo,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  source.label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: OcinColors.indigo,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (message.lessonId != null) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () =>
                          screen.widget.onOpenLesson(message.lessonId!),
                      icon: const Icon(Icons.menu_book_outlined, size: 15),
                      label: const Text('Baca materinya'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        textStyle: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final bool canChat;
  final VoidCallback onSend;
  final VoidCallback onPremium;

  const _Composer({
    required this.controller,
    required this.canChat,
    required this.onSend,
    required this.onPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: const BoxDecoration(
        color: OcinColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
      ),
      child: canChat
          ? Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    decoration: InputDecoration(
                      hintText: 'Tanya Ocin...',
                      filled: true,
                      fillColor: OcinColors.cream,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: OcinColors.indigo,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: onSend,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kuota chat harian habis.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: OcinColors.ink,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: onPremium,
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('Upgrade'),
                ),
              ],
            ),
    );
  }
}
