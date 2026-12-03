import '../../../../src.dart';

/// "Ishni yakunlash" (dizayn E3.5): yakuniy summa, ishdan keyingi rasmlar va izoh.
class FinishOrderPage extends StatefulWidget {
  final String number;

  const FinishOrderPage({super.key, required this.number});

  @override
  State<FinishOrderPage> createState() => _FinishOrderPageState();
}

class _FinishOrderPageState extends State<FinishOrderPage> {
  // STATIK: dizayndagi namuna izoh.
  final _comment = TextEditingController(text: "Unitaz o'rnatildi, eski quvur almashtirildi. Oqish yo'q.");
  int? _amount;
  String _note = '';

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _editAmount(OrderEntity order) async {
    final result = await EditAmountSheet.show(
      context,
      servicePrice: order.price,
      amount: _amount ?? order.total,
      note: _note,
    );
    if (result == null || !mounted) return;
    setState(() {
      _amount = result.amount;
      _note = result.note;
    });
  }

  Future<void> _finish(OrderEntity order) async {
    final s = context.s;
    final c = context.color;
    final amount = _amount ?? order.total;
    // "Ishni yakunlaysizmi?" (dizayn E9.5).
    final confirmed = await AppDialog.confirm(
      context,
      icon: context.appSvgs.tickSquareBold,
      tone: DialogTone.success,
      title: s.finishWorkTitle,
      message: s.finishWorkText,
      cancelLabel: s.back,
      confirmLabel: s.yesDone,
      confirmIcon: context.appSvgs.check,
      confirmVariant: AppButtonVariant.success,
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.success.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                s.amountReceivedFromClient,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              s.money(amount),
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.success,
              ),
            ),
          ],
        ),
      ),
    );
    if (!confirmed || !mounted) return;
    final bloc = context.read<OrdersBloc>()
      ..add(OrderFinished(
        order.number,
        amount: amount,
        priceNote: _note.isEmpty ? null : _note,
        comment: _comment.text.trim().isEmpty ? null : _comment.text.trim(),
      ));
    await bloc.stream.firstWhere((state) => !state.isBusy(order.number));
    if (!mounted) return;
    context.pushReplacement(AppRoutes.orderDonePath(order.number));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        final order = state.byNumber(widget.number);
        if (order == null) return const NotFoundPage();
        final amount = _amount ?? order.total;
        final extra = amount - order.price;
        final duration = order.workDuration ?? Duration.zero;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: UstaAppBar(title: Text(s.finishWork)),
          body: ListView(
            padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
            children: [
              AppCard(
                child: Column(
                  children: [
                    OrderServiceRow(
                      kind: order.kind,
                      title: order.serviceTitle,
                      subtitle: '${order.number} · ${order.clientName}',
                    ),
                    const SizedBox(height: 12),
                    Divider(color: c.border, height: 1),
                    const SizedBox(height: 12),
                    KeyValueRow(label: s.servicePrice, value: s.money(order.price)),
                    const SizedBox(height: 10),
                    KeyValueRow(label: s.workTime, value: s.durationText(duration)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.amountFromClient,
                            style: context.appTextTheme.labelLarge.copyWith(
                              fontSize: 13,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              s.money(amount),
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        AppButton.tonal(
                          label: s.edit,
                          icon: context.appSvgs.edit,
                          height: 36,
                          onPressed: () => _editAmount(order),
                        ),
                      ],
                    ),
                    if (extra > 0) ...[
                      const SizedBox(height: 12),
                      InfoBanner(
                        text: s.extraAmountLine(s.money(order.price), s.money(extra)),
                        iconColor: c.textSecondary,
                        background: c.surfaceSecondary,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppTextField(
                controller: _comment,
                label: s.commentOptional,
                hint: s.workCommentHint,
                maxLines: 3,
              ),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: AppButton.success(
              label: s.finishShort,
              icon: context.appSvgs.tickSquareBold,
              expand: true,
              height: 52,
              loading: state.isBusy(order.number),
              onPressed: () => _finish(order),
            ),
          ),
        );
      },
    );
  }
}
