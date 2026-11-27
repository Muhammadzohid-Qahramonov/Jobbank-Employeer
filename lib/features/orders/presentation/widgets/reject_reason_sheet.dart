import '../../../../src.dart';

/// "Rad etish sababi" oynasi (dizayn E2.4: 4 ta sabab). Tanlangan sabab matnini qaytaradi.
class RejectReasonSheet extends StatefulWidget {
  const RejectReasonSheet({super.key});

  static Future<String?> show(BuildContext context) =>
      showAppSheet<String>(context, builder: (_) => const RejectReasonSheet());

  @override
  State<RejectReasonSheet> createState() => _RejectReasonSheetState();
}

class _RejectReasonSheetState extends State<RejectReasonSheet> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final reasons = [
      s.reasonTooFar,
      s.reasonNotMyJob,
      s.reasonNoTools,
      s.reasonOther,
    ];
    return AppSheetBody(
      title: s.rejectReasonTitle,
      subtitle: s.rejectReasonHintNew,
      children: [
        for (var i = 0; i < reasons.length; i++)
          SheetActionTile.choice(
            title: reasons[i],
            selected: i == _selected,
            onTap: () => setState(() => _selected = i),
          ),
        const SizedBox(height: 2),
        SheetButtonsRow(
          left: AppButton.tonal(
            label: s.cancel,
            height: 52,
            onPressed: () => Navigator.of(context).pop(),
          ),
          right: AppButton.danger(
            label: s.reject,
            height: 52,
            onPressed: () => Navigator.of(context).pop(reasons[_selected]),
          ),
        ),
      ],
    );
  }
}
