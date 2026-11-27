import '../../src.dart';

/// Radio tugmali tanlov qatori (dizayn E1.5, E2.4): tanlangani — och ko'k fon
/// va ko'k hoshiya. [badge] berilsa (masalan "Tez orada") — qator o'chiq.
class RadioTile extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback? onTap;

  /// O'ng tomondagi kulrang yorliq; berilsa qator o'chiq ko'rinadi.
  final String? badge;

  const RadioTile({
    super.key,
    required this.title,
    required this.selected,
    this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final disabled = badge != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? c.primaryLight : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? c.primary : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            child: Row(
              children: [
                AppRadio(selected: selected),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: disabled ? c.textSecondary : c.textPrimary,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.surfaceSecondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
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
