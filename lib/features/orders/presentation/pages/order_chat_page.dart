import '../../../../src.dart';

/// Mijoz bilan chat (dizayn E3.8).
class OrderChatPage extends StatelessWidget {
  final String number;

  const OrderChatPage({super.key, required this.number});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatBloc>()..add(ChatOpened(number)),
      child: _ChatView(number: number),
    );
  }
}

class _ChatView extends StatefulWidget {
  final String number;

  const _ChatView({required this.number});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final value = (text ?? _input.text).trim();
    if (value.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(value));
    _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final order = context.select<OrdersBloc, OrderEntity?>((b) => b.state.byNumber(widget.number));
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
        title: order == null
            ? Text(widget.number)
            : Row(
                children: [
                  InitialsAvatar(name: order.clientName, size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.clientName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.appTextTheme.titleMedium.copyWith(fontSize: 15),
                        ),
                        Text(
                          '${order.number} · ${order.serviceTitle}',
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
      body: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.messages.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              for (final message in state.messages) _MessageView(message: message),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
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
                Text(
                  s.hm(message.time),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: mine ? AppColors.cFFFFFF.withValues(alpha: 0.75) : c.hint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
