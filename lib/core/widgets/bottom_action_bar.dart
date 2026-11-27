import '../../src.dart';

/// Sahifa pastidagi yopishqoq panel (dizayn: `BottomBar` — oq fon, yuqorida
/// chegara, padding 12/16/30/16). Ichiga odatda bitta yoki ikkita tugma.
class BottomActionBar extends StatelessWidget {
  final Widget child;

  const BottomActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: keyboard ? 12 : 16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: child,
        ),
      ),
    );
  }
}
