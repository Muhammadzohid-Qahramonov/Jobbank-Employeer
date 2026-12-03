import '../../../../src.dart';

/// "Viloyat / shahar *" maydoni — bosilganda viloyat tanlash oynasi (E1.5).
class RegionPickerField extends StatelessWidget {
  final String regionSlug;
  final ValueChanged<String> onChanged;

  const RegionPickerField({super.key, required this.regionSlug, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return PickerField(
      label: s.regionCity,
      requiredMark: true,
      value: Regions.bySlug(regionSlug).nameOf(context.lang),
      icon: context.appSvgs.location,
      onTap: () async {
        final slug = await RegionSheet.show(context, regionSlug);
        if (slug != null) onChanged(slug);
      },
    );
  }
}

/// "Viloyatni tanlang" oynasi (dizayn E1.5). Hozircha faqat Toshkent shahri.
class RegionSheet extends StatefulWidget {
  final String current;

  const RegionSheet({super.key, required this.current});

  static Future<String?> show(BuildContext context, String current) {
    // Liquid Glass sheet (mijoz ilovasidagi kabi).
    return showGlassSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RegionSheet(current: current),
    );
  }

  @override
  State<RegionSheet> createState() => _RegionSheetState();
}

class _RegionSheetState extends State<RegionSheet> {
  late String _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(title: s.chooseRegion),
            const SizedBox(height: 16),
            for (final region in Regions.all)
              RadioTile(
                title: region.nameOf(context.lang),
                selected: region.slug == _selected,
                badge: region.available ? null : s.comingSoon,
                onTap: () => setState(() => _selected = region.slug),
              ),
            const SizedBox(height: 8),
            AppButton(
              label: s.choose,
              expand: true,
              onPressed: () => Navigator.of(context).pop(_selected),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tumanlar ro'yxati: "Barchasi" va 12 tuman (dizayn E1.4 / E5.2).
class DistrictsChecklist extends StatelessWidget {
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const DistrictsChecklist({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final all = Districts.all;
    final allSelected = selected.length == all.length;

    Widget row({
      required String title,
      required bool checked,
      required VoidCallback onTap,
      String? trailing,
      bool header = false,
    }) {
      return InkWell(
        onTap: onTap,
        child: Container(
          color: header ? c.appBar : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              AppCheckbox(value: checked, onChanged: (_) => onTap()),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 15,
                    fontWeight: header ? FontWeight.w700 : (checked ? FontWeight.w600 : FontWeight.w500),
                    color: header || checked ? c.textPrimary : c.textSecondary,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing,
                  style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(s.districts, style: context.appTextTheme.titleMedium.copyWith(fontSize: 15))),
            Text(
              s.selectedCount(selected.length),
              style: context.appTextTheme.textNavigation.copyWith(fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.zero,
          shadow: false,
          child: Column(
            children: [
              row(
                title: s.all,
                checked: allSelected,
                header: true,
                trailing: s.districtsCount(all.length),
                onTap: () => onChanged(allSelected ? [] : [for (final d in all) d.slug]),
              ),
              for (final district in all) ...[
                Divider(color: c.border, height: 1),
                row(
                  title: district.nameOf(context.lang),
                  checked: selected.contains(district.slug),
                  onTap: () {
                    final next = [...selected];
                    if (!next.remove(district.slug)) next.add(district.slug);
                    onChanged(next);
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
