import 'dart:io';

import '../../../../src.dart';

/// Mijoz bilan chat (dizayn E3.8).
///
/// [thread] — "Xabarlar" ro'yxatidan ochilganda mijoz ismi va rasmi
/// (buyurtma bosh ro'yxatda bo'lmasa ham sarlavha to'liq chiqadi).
class OrderChatPage extends StatelessWidget {
  final String number;
  final ChatThreadEntity? thread;

  const OrderChatPage({super.key, required this.number, this.thread});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatBloc>()..add(ChatOpened(number)),
      child: _ChatView(number: number, thread: thread),
    );
  }
}

class _ChatView extends StatefulWidget {
  final String number;
  final ChatThreadEntity? thread;

  const _ChatView({required this.number, this.thread});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();

  /// Real vaqt: `private-order.{id}` → `message.sent`, `messages.read`.
  /// Davriy so'rov yo'q — faqat hodisa kelganda va qayta ulanganda.
  /// O'qilmaganlar soni (`dispose` da context ishlatib bo'lmaydi).
  late final ChatUnreadBloc _unread;

  /// Ekranda allaqachon ko'rsatilgan xabarlar — faqat yangilari animatsiya
  /// bilan chiqadi (birinchi yuklanishdagilar — animatsiyasiz).
  final Set<String> _seen = {};
  bool _initialized = false;
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    // Chat ochildi — xabarlari o'qilgan (`getChat` `messages/read` yuboradi).
    // Real vaqt (yangi xabar, mijoz o'qigani) — ChatBloc ichida.
    _unread = context.read<ChatUnreadBloc>()..add(ChatUnreadChatOpened(widget.number));
    // Klaviatura ochilganda oxirgi xabarlar ko'rinib tursin.
    _focus.addListener(() {
      if (!_focus.hasFocus) return;
      Future<void>.delayed(const Duration(milliseconds: 320), () {
        if (mounted) _scrollToBottom();
      });
    });
  }

  @override
  void dispose() {
    _unread.add(ChatUnreadChatClosed(widget.number));
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  /// Yangi xabar keldi: pastga yaqin bo'lsa (yoki o'zimiz yozgan bo'lsak) —
  /// ro'yxat pastga suriladi.
  void _onMessagesChanged(ChatState state) {
    final count = state.messages.length;
    if (count > _lastCount && _lastCount > 0) {
      final last = state.messages.last;
      // Mijozdan yangi xabar — kichik vibratsiya.
      if (!last.mine && !last.isSystem) AppHaptics.newMessage();
      if (_scroll.hasClients) {
        final nearBottom = _scroll.position.maxScrollExtent - _scroll.offset < 160;
        if (nearBottom || last.mine) _scrollToBottom();
      }
    }
    if (!_initialized && state.status == RequestStatus.success) {
      _initialized = true;
      _seen.addAll(state.messages.map((m) => m.viewKey));
      _scrollToBottom();
    }
    _lastCount = count;
  }

  /// Kamera yoki galereyadan rasm (galereyadan 5 tagacha) — darhol
  /// yuboriladi; maydondagi matn rasm izohi bo'ladi (mijoz ilovasidagidek).
  Future<void> _pickPhotos() async {
    final s = context.s;
    final choice = await ImageSourceSheet.show(context, title: s.attachPhoto, hints: false);
    if (choice == null || choice == ImageSourceChoice.delete || !mounted) return;
    final picker = sl<ImagePickerService>();
    final List<String> files;
    try {
      if (choice == ImageSourceChoice.camera) {
        final file = await picker.pickImage(camera: true);
        files = [if (file != null) file.path];
      } else {
        files = [for (final f in await picker.pickImages(limit: 5)) f.path];
      }
    } catch (_) {
      return; // Ruxsat berilmadi / bekor qilindi.
    }
    if (files.isEmpty || !mounted) return;
    context.read<ChatBloc>().add(ChatMessageSent(_input.text, files: files));
    _input.clear();
    _scrollToBottom();
  }

  void _send([String? text]) {
    final value = (text ?? _input.text).trim();
    if (value.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(value));
    _input.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final order = context.select<OrdersBloc, OrderEntity?>((b) => b.state.byNumber(widget.number));
    final thread = widget.thread;
    final quickReplies = [s.replyOnTheWay, s.replyFiveMinutes, s.replyArrived];

    return Scaffold(
      // Xabarlar shisha panel ortidan o'tadi; "orqaga" — shisha doira.
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(
        centerTitle: false,
        titleSpacing: 10,
        title: Row(
          children: [
            InitialsAvatar(
              name: order?.clientName ?? thread?.clientName ?? widget.number,
              size: 40,
              imageUrl: order?.clientAvatar ?? thread?.clientAvatar,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order?.clientName ?? thread?.clientName ?? widget.number,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTextTheme.titleMedium.copyWith(fontSize: 15),
                  ),
                  Text(
                    '${widget.number} · ${order?.serviceTitle ?? thread?.serviceTitle ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (order != null)
            IconButton(
              tooltip: s.call,
              icon: AppSvgIcon(context.appSvgs.calling, size: 22, color: c.success),
              onPressed: () => OrderActions.callClient(context, order),
            ),
        ],
      ),
      body: BlocConsumer<ChatBloc, ChatState>(
        listenWhen: (a, b) => a.messages.length != b.messages.length || a.status != b.status,
        listener: (context, state) => _onMessagesChanged(state),
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.messages.isEmpty) {
            return const BelowAppBar(child: Center(child: CircularProgressIndicator()));
          }
          if (!_initialized && state.status == RequestStatus.success) {
            _seen.addAll(state.messages.map((m) => m.viewKey));
          }
          return ListView(
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 16),
            children: [
              for (final message in state.messages)
                _MessageAppear(
                  key: ValueKey(message.viewKey),
                  // Yangi xabar: o'zimizniki o'ngdan, mijozniki chapdan uchib kiradi.
                  animate: _seen.add(message.viewKey),
                  fromRight: message.mine,
                  system: message.isSystem,
                  child: _MessageView(message: message),
                ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final reply in quickReplies) AppChip(label: reply, onTap: () => _send(reply)),
                ],
              ),
            ],
          );
        },
      ),
      // Yozish maydoni klaviatura ustida: Scaffold `bottomNavigationBar` ni
      // klaviatura bilan birga ko'tarmaydi — klaviatura balandligicha bo'shliq.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                focusNode: _focus,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                style: context.appTextTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: s.writeMessage,
                  fillColor: c.surfaceSecondary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: c.primary),
                  ),
                  suffixIcon: IconButton(
                    icon: AppSvgIcon(context.appSvgs.camera, color: c.textSecondary),
                    onPressed: _pickPhotos,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: c.primary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _send,
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: AppSvgIcon(context.appSvgs.sendBold, size: 22, color: AppColors.cFFFFFF),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final ChatMessageEntity message;

  const _MessageView({required this.message});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;

    if (message.isSystem) {
      final text = switch (message.event!) {
        ChatSystemEvent.assigned => s.chatAssigned(s.relativeDay(message.time), s.hm(message.time)),
        ChatSystemEvent.started => s.chatStarted(s.hm(message.time)),
      };
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: c.surfaceSecondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              text,
              style: context.appTextTheme.labelSmall,
            ),
          ),
        ),
      );
    }

    final mine = message.mine;
    final sending = mine && message.sendStatus == ChatSendStatus.sending;
    final failed = mine && message.sendStatus == ChatSendStatus.failed;
    final metaColor = mine ? AppColors.cFFFFFF.withValues(alpha: 0.75) : c.hint;
    final bubble = Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.w * 0.68),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: mine ? c.primary : c.surfaceSecondary,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.attachments.isNotEmpty) ...[
                _ChatMedia(attachments: message.attachments, width: context.w * 0.68 - 28),
                if (message.text.isNotEmpty) const SizedBox(height: 8),
              ],
              if (message.text.isNotEmpty)
                Text(
                  message.text,
                  style: context.appTextTheme.bodyMedium.copyWith(
                    color: mine ? AppColors.cFFFFFF : c.textPrimary,
                  ),
                ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.hm(message.time),
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: metaColor,
                    ),
                  ),
                  // Telegram kabi: yuborilmoqda — soat, yuborildi — ✓,
                  // mijoz o'qidi — ✓✓, yuborilmadi — ogohlantirish.
                  if (mine) ...[
                    const SizedBox(width: 4),
                    AppSvgIcon(
                      sending
                          ? context.appSvgs.timeCircle
                          : failed
                              ? context.appSvgs.dangerBold
                              : (message.read ? context.appSvgs.checkCheck : context.appSvgs.checkLine),
                      size: message.read && !sending && !failed ? 15 : 13,
                      color: failed || message.read ? AppColors.cFFFFFF : metaColor,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!failed) return Padding(padding: const EdgeInsets.only(bottom: 10), child: bubble);
    // Yuborilmadi: ostida xato matni va "Qayta urinish".
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Opacity(opacity: 0.7, child: bubble),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.read<ChatBloc>().add(ChatMessageRetried(message.id)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.w * 0.8),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${message.error ?? s.messageNotSent} · '),
                    TextSpan(
                      text: s.retry,
                      style: TextStyle(fontWeight: FontWeight.w700, color: c.primary),
                    ),
                  ],
                ),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500,
                  color: c.danger,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Xabardagi rasm / videolar: bitta bo'lsa — keng, bir nechta bo'lsa — 2
/// ustunli to'r. Rasm bosilsa to'liq ekranda ochiladi ([ImageViewer],
/// surib boshqalariga o'tiladi); video — tashqi pleyerda.
class _ChatMedia extends StatelessWidget {
  final List<ChatAttachment> attachments;

  /// Pufakcha ichidagi eng katta kenglik.
  final double width;

  const _ChatMedia({required this.attachments, required this.width});

  void _open(BuildContext context, ChatAttachment item) {
    if (item.isVideo) {
      if (item.isNetwork) launchUrl(Uri.parse(item.path), mode: LaunchMode.externalApplication);
      return;
    }
    final photos = [for (final a in attachments) if (!a.isVideo) a.path];
    final index = photos.indexOf(item.path);
    ImageViewer.show(context, photos, index: index < 0 ? 0 : index);
  }

  @override
  Widget build(BuildContext context) {
    final single = attachments.length == 1;
    final double tile = single ? (width > 240 ? 240 : width) : (width - 4) / 2;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final item in attachments)
          GestureDetector(
            onTap: () => _open(context, item),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: tile,
                height: single ? tile * 0.75 : tile,
                child: _ChatMediaImage(item: item),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChatMediaImage extends StatelessWidget {
  final ChatAttachment item;

  const _ChatMediaImage({required this.item});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final preview = item.preview;
    final placeholder = ColoredBox(
      color: c.border,
      child: Center(child: AppSvgIcon(context.appSvgs.image, size: 24, color: c.hint)),
    );
    final Widget image = preview == null
        ? placeholder
        : preview.startsWith('http')
            ? CachedNetworkImage(
                imageUrl: preview,
                fit: BoxFit.cover,
                memCacheWidth: 600,
                placeholder: (_, __) => placeholder,
                errorWidget: (_, __, ___) => placeholder,
              )
            : Image.file(
                File(preview),
                fit: BoxFit.cover,
                cacheWidth: 600,
                errorBuilder: (_, __, ___) => placeholder,
              );
    if (!item.isVideo) return image;
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.c000000.withValues(alpha: 0.45), shape: BoxShape.circle),
            child: const Icon(Icons.play_arrow_rounded, color: AppColors.cFFFFFF, size: 26),
          ),
        ),
      ],
    );
  }
}

/// iMessage uslubidagi paydo bo'lish: pufakcha yon tomondan siljib, biroz
/// kattalashib va shaffoflikdan chiqib keladi. Tizim xabarlari — faqat
/// shaffoflik va kichik kattalashish.
class _MessageAppear extends StatefulWidget {
  final Widget child;
  final bool animate;
  final bool fromRight;
  final bool system;

  const _MessageAppear({
    super.key,
    required this.child,
    required this.animate,
    required this.fromRight,
    required this.system,
  });

  @override
  State<_MessageAppear> createState() => _MessageAppearState();
}

class _MessageAppearState extends State<_MessageAppear> with SingleTickerProviderStateMixin {
  // Kontroller faqat yangi kelgan (animatsiyali) xabar uchun yaratiladi:
  // tarixdagi xabarlar uchun ticker va animatsiya obyektlari kerak emas.
  AnimationController? _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    if (!widget.animate) return;
    final controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _controller = controller;
    _fade = CurvedAnimation(parent: controller, curve: const Interval(0, 0.5, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: Offset(widget.system ? 0 : (widget.fromRight ? 0.45 : -0.45), widget.system ? 0.2 : 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));
    _scale = Tween<double>(begin: widget.system ? 0.9 : 0.8, end: 1).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutBack),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || controller.isCompleted) return widget.child;
    final alignment = widget.system
        ? Alignment.center
        : (widget.fromRight ? Alignment.bottomRight : Alignment.bottomLeft);
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, alignment: alignment, child: widget.child),
      ),
    );
  }
}
