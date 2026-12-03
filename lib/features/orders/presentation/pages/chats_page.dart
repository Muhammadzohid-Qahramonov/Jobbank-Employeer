import '../../../../src.dart';

/// "Xabarlar" — mijozlar bilan suhbatlar ro'yxati (`GET /user/chats`).
/// Buyurtmalar sahifasining AppBar'idagi xabar tugmasidan ochiladi.
///
/// Ma'lumot, qidiruv, o'chirish va real vaqt — [ChatsBloc] da. Ro'yxat
/// yuklanganda AppBar va pastki menyudagi raqam ([ChatUnreadBloc]) ham
/// shu ro'yxat bilan tenglashadi.
class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatsBloc>()..add(const ChatsStarted()),
      child: const _ChatsView(),
    );
  }
}

class _ChatsView extends StatefulWidget {
  const _ChatsView();

  @override
  State<_ChatsView> createState() => _ChatsViewState();
}

/// Holat yo'q — faqat qidiruv maydonining controller'i (UI resursi).
class _ChatsViewState extends State<_ChatsView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() => RefreshSignal.run(
        (done) => context.read<ChatsBloc>().add(ChatsStarted(silent: true, done: done)),
      );

  Future<void> _open(ChatThreadEntity thread) async {
    final bloc = context.read<ChatsBloc>();
    await context.push(AppRoutes.orderChatPath(thread.orderNumber), extra: thread);
    // Qaytganda o'qilmaganlar soni va oxirgi xabar yangilanadi.
    bloc.add(const ChatsStarted(silent: true));
  }

  /// Bosib turilganda: "Profilni ko'rish", "Chatni ochish", "O'chirish".
  Future<void> _menu(ChatThreadEntity thread, Offset position) async {
    final s = context.s;
    final c = context.color;
    PressEffect.light();
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    PopupMenuItem<_ChatAction> item(_ChatAction value, String icon, String title, Color color) => PopupMenuItem(
          value: value,
          height: 46,
          child: Row(
            children: [
              AppSvgIcon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        );
    final action = await showMenu<_ChatAction>(
      context: context,
      position: RelativeRect.fromRect(position & const Size(1, 1), Offset.zero & overlay.size),
      color: c.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        item(_ChatAction.profile, context.appSvgs.userRound, s.viewProfile, c.textPrimary),
        item(_ChatAction.open, context.appSvgs.chat, s.openChat, c.textPrimary),
        item(_ChatAction.delete, context.appSvgs.delete, s.delete, c.danger),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _ChatAction.profile:
        await ClientProfileSheet.show(context, thread);
      case _ChatAction.open:
        await _open(thread);
      case _ChatAction.delete:
        await _delete(thread);
    }
  }

  /// Suhbatni ro'yxatdan o'chirish (faqat shu qurilmada; mijoz yangi xabar
  /// yozsa, suhbat yana paydo bo'ladi). Natija — [ChatsState.deletion].
  Future<void> _delete(ChatThreadEntity thread) async {
    final s = context.s;
    final confirmed = await AppDialog.confirm(
      context,
      icon: context.appSvgs.delete,
      tone: DialogTone.danger,
      title: s.deleteChatTitle,
      message: s.deleteChatConfirm(thread.clientName),
      confirmLabel: s.delete,
      confirmVariant: AppButtonVariant.dangerSolid,
    );
    if (!confirmed || !mounted) return;
    context.read<ChatsBloc>().add(ChatDeleted(thread));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;

    return MultiBlocListener(
      listeners: [
        // AppBar va pastki menyudagi raqam ro'yxat bilan bir xil bo'lsin.
        BlocListener<ChatsBloc, ChatsState>(
          listenWhen: (a, b) => b.status == RequestStatus.success && a.threads != b.threads,
          listener: (context, state) => context.read<ChatUnreadBloc>().add(ChatUnreadThreadsLoaded(state.threads)),
        ),
        BlocListener<ChatsBloc, ChatsState>(
          listenWhen: (a, b) => b.deletion != null && !identical(a.deletion, b.deletion),
          listener: (context, state) {
            final error = state.deletion!.error;
            if (error != null) {
              AppToast.error(context, error);
            } else {
              AppToast.success(context, s.chatDeleted);
            }
          },
        ),
      ],
      child: BlocBuilder<ChatsBloc, ChatsState>(
        builder: (context, state) => _body(context, state),
      ),
    );
  }

  Widget _body(BuildContext context, ChatsState state) {
    final s = context.s;
    final c = context.color;
    final threads = state.visible;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.chats)),
      body: AppRefresh(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: 8 + UstaAppBar.topInset(context), bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                height: 46,
                child: TextField(
                  controller: _search,
                  onChanged: (q) => context.read<ChatsBloc>().add(ChatsSearchChanged(q)),
                  style: context.appTextTheme.bodyMedium.copyWith(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: s.chatsSearchHint,
                    hintStyle: context.appTextTheme.bodyMedium.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.hint,
                    ),
                    contentPadding: EdgeInsets.zero,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: AppSvgIcon(context.appSvgs.search, size: 18, color: c.hint),
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: InfoBanner(
                text: s.chatOpensAfterAccept,
                background: c.primaryLight,
                style: context.appTextTheme.bodySmall.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: c.primary,
                ),
              ),
            ),
            if ((state.status == RequestStatus.initial || state.status == RequestStatus.loading) &&
                state.threads.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.error != null && state.threads.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: ErrorView(
                  message: state.error!,
                  onRetry: () => context.read<ChatsBloc>().add(const ChatsStarted()),
                ),
              )
            else if (threads.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: EmptyView(icon: context.appSvgs.chat, title: s.noChats),
              )
            else
              for (var i = 0; i < threads.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 84, right: 16),
                    child: Divider(height: 1, thickness: 1, color: c.border),
                  ),
                _ChatTile(
                  thread: threads[i],
                  onTap: () => _open(threads[i]),
                  onLongPress: (position) => _menu(threads[i], position),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

enum _ChatAction { profile, open, delete }

class _ChatTile extends StatelessWidget {
  final ChatThreadEntity thread;
  final VoidCallback onTap;

  /// Bosib turish — barmoq turgan joyda menyu.
  final ValueChanged<Offset> onLongPress;

  const _ChatTile({required this.thread, required this.onTap, required this.onLongPress});

  /// Bugun — "14:05", aks holda "Kecha" / "12-noyabr".
  static String _time(AppStrings s, DateTime t) {
    final now = DateTime.now();
    final today = t.year == now.year && t.month == now.month && t.day == now.day;
    return today ? s.hm(t) : s.relativeDay(t);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final unread = thread.unread > 0;
    final body = thread.lastHasMedia ? s.photoMessage : thread.lastMessage;
    // Barmoq tekkan joy (menyu shu yerda ochiladi) — `Listener` bosishni
    // o'zi qabul qilmaydi, InkWell avvalgidek ishlaydi.
    var position = Offset.zero;
    return Listener(
      onPointerDown: (e) => position = e.position,
      child: InkWell(
        onTap: onTap,
        onLongPress: () => onLongPress(position),
        child: SizedBox(
          height: 76,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                InitialsAvatar(name: thread.clientName, size: 56, imageUrl: thread.clientAvatar),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              thread.clientName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.appTextTheme.titleSmall.copyWith(fontSize: 15),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _time(s, thread.lastAt),
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 12,
                              fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                              color: unread ? c.primary : c.hint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${thread.orderNumber} · ${thread.serviceTitle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTextTheme.bodySmall.copyWith(fontSize: 11, color: c.hint),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (thread.lastHasMedia) ...[
                            AppSvgIcon(context.appSvgs.image, size: 14, color: c.textSecondary),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              thread.lastFromMe ? '${s.youPrefix}: $body' : body,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 13,
                                height: 16 / 13,
                                fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                                color: unread ? c.textPrimary : c.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (unread)
                            Container(
                              constraints: const BoxConstraints(minWidth: 20),
                              height: 20,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(10)),
                              child: Text(
                                '${thread.unread}',
                                style: const TextStyle(
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontSize: 11,
                                  height: 1,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.cFFFFFF,
                                ),
                              ),
                            )
                          else if (thread.lastFromMe)
                            // ✓ — yuborildi, ✓✓ — mijoz o'qidi.
                            AppSvgIcon(
                              thread.lastRead ? context.appSvgs.checkCheck : context.appSvgs.checkLine,
                              size: 16,
                              color: c.primary,
                            ),
                        ],
                      ),
                    ],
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


/// Mijoz haqida qisqa ma'lumot ("Profilni ko'rish"): rasm, ism, telefon,
/// buyurtma; "Qo'ng'iroq qilish" va "Buyurtmani ochish".
class ClientProfileSheet extends StatelessWidget {
  final ChatThreadEntity thread;

  const ClientProfileSheet({super.key, required this.thread});

  static Future<void> show(BuildContext context, ChatThreadEntity thread) =>
      showAppSheet<void>(context, builder: (_) => ClientProfileSheet(thread: thread));

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final order = context.select<OrdersBloc, OrderEntity?>((b) => b.state.byNumber(thread.orderNumber));
    final phone = order?.clientPhone ?? '';
    final canCall = phone.isNotEmpty && !phone.contains('*');
    return AppSheetBody(
      children: [
        Center(
          child: InitialsAvatar(
            name: thread.clientName,
            size: 88,
            imageUrl: thread.clientAvatar ?? order?.clientAvatar,
          ),
        ),
        Text(
          thread.clientName,
          textAlign: TextAlign.center,
          style: context.appTextTheme.headlineSmall.copyWith(fontSize: 20),
        ),
        if (phone.isNotEmpty)
          Text(
            PhoneUtils.display(phone),
            textAlign: TextAlign.center,
            style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.surfaceSecondary, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              AppSvgIcon(context.appSvgs.document, size: 18, color: c.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${thread.orderNumber} · ${thread.serviceTitle}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.titleSmall.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        if (canCall)
          AppButton(
            label: s.makeCall,
            icon: context.appSvgs.calling,
            height: 52,
            expand: true,
            onPressed: () {
              Navigator.of(context).pop();
              sl<UrlLauncherService>().makePhoneCall(phone.replaceAll(' ', ''));
            },
          ),
        AppButton.tonal(
          label: s.openOrder,
          icon: context.appSvgs.document,
          height: 52,
          expand: true,
          onPressed: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.orderDetailPath(thread.orderNumber));
          },
        ),
      ],
    );
  }
}
