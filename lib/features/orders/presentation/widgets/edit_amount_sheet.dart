import '../../../../src.dart';

/// "Summani tahrirlash" natijasi.
class AmountEdit {
  final int amount;
  final String note;

  const AmountEdit(this.amount, this.note);
}

/// Yakuniy summani tahrirlash oynasi (dizayn E3.6).
class EditAmountSheet extends StatefulWidget {
  final int servicePrice;
  final int amount;
  final String note;

  const EditAmountSheet({
    super.key,
    required this.servicePrice,
    required this.amount,
    required this.note,
  });

  static Future<AmountEdit?> show(
    BuildContext context, {
    required int servicePrice,
    required int amount,
    String note = '',
  }) {
    // Liquid Glass sheet (mijoz ilovasidagi kabi).
    return showGlassSheet<AmountEdit>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => EditAmountSheet(servicePrice: servicePrice, amount: amount, note: note),
    );
  }

  @override
  State<EditAmountSheet> createState() => _EditAmountSheetState();
}

class _EditAmountSheetState extends State<EditAmountSheet> {
  late final _amount = TextEditingController(text: formatNumber(widget.amount));
  late final _note = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _add(int value) {
    final next = ThousandsInputFormatter.parse(_amount.text) + value;
    _amount.text = formatNumber(next);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final bigStyle = TextStyle(
      fontFamily: AppTextStyles.fontFamily,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: c.textPrimary,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        minimum: const EdgeInsets.only(bottom: 16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTitle(title: s.editAmountTitle, subtitle: s.editAmountHint),
              const SizedBox(height: 16),
              FieldLabel(label: s.finalAmount, requiredMark: true),
              const SizedBox(height: 8),
              TextField(
                controller: _amount,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: const [ThousandsInputFormatter()],
                style: bigStyle,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        s.sum,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.servicePriceLine(s.money(widget.servicePrice)),
                style: context.appTextTheme.caption.copyWith(color: c.hint, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final add in const [10000, 20000, 50000])
                    AppChip(label: '+${formatNumber(add)}', onTap: () => _add(add)),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _note,
                label: s.commentOptional,
                hint: s.amountNoteHint,
                prefix: Padding(
                  padding: const EdgeInsets.only(left: 14, right: 8),
                  child: AppSvgIcon(context.appSvgs.edit, size: 20, color: c.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppButton.tonal(
                      label: s.cancel,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: s.save,
                      icon: context.appSvgs.check,
                      onPressed: () {
                        final value = ThousandsInputFormatter.parse(_amount.text);
                        if (value <= 0) return;
                        Navigator.of(context).pop(AmountEdit(value, _note.text.trim()));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
