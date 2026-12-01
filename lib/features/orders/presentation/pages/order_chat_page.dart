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
  }

  @override
  void dispose() {
    _unread.add(ChatUnreadChatClosed(widget.number));
    _input.dispose();
    _scroll.dispose();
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
    if (count > _lastCount && _lastCount > 0 && _scroll.hasClients) {
      final nearBottom = _scroll.position.maxScrollExtent - _scroll.offset < 160;
      if (nearBottom || state.messages.last.mine) _scrollToBottom();
    }
    if (!_initialized && state.status == RequestStatus.success) {
      _initialized = true;
      _seen.addAll(state.messages.map((m) => m.viewKey));
      _scrollToBottom();
    }
    _lastCount = count;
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
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 10,
        // Dizayn E3.8: chap va o'ngda 16 bo'shliq, 40×40 dumaloq "orqaga".
        automaticallyImplyLeading: false,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: CircleIconButton(
              icon: context.appSvgs.arrowLeft,
              color: c.textPrimary,
              background: c.surfaceSecondary,
              size: 40,
              iconSize: 20,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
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
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 16),
              child: CircleIconButton(
                icon: context.appSvgs.calling,
                color: c.success,
                size: 40,
                iconSize: 20,
                onTap: () => OrderActions.callClient(context, order),
              ),
            ),
        ],
      ),
      body: BlocConsumer<ChatBloc, ChatState>(
        listenWhen: (a, b) => a.messages.length != b.messages.length || a.status != b.status,
        listener: (context, state) => _onMessagesChanged(state),
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.messages.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!_initialized && state.status == RequestStatus.success) {
            _seen.addAll(state.messages.map((m) => m.viewKey));
          }
          return ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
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
                    onPressed: () => ImageSourceSheet.show(context, title: s.attachPhoto),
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
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: widget.animate ? 0 : 1,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(widget.system ? 0 : (widget.fromRight ? 0.45 : -0.45), widget.system ? 0.2 : 0.15),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  late final Animation<double> _scale = Tween<double>(begin: widget.system ? 0.9 : 0.8, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isCompleted) return widget.child;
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
