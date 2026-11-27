import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Mutaxassislik chiplari (bir nechtasini tanlash mumkin) — profilni
/// tahrirlash (E8.2).
class SpecialtyChips extends StatelessWidget {
  final List<ServiceKind> selected;
  final ValueChanged<List<ServiceKind>> onChanged;

  const SpecialtyChips({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kind in ServiceKind.values)
          AppChip(
            label: kind.specialtyOf(context.lang),
            selected: selected.contains(kind),
            onTap: () => onChanged(toggleSpecialty(selected, kind)),
          ),
      ],
    );
  }
}

/// Mutaxassislikni qo'shadi / olib tashlaydi (tartib — [ServiceKind] tartibida).
List<ServiceKind> toggleSpecialty(List<ServiceKind> selected, ServiceKind kind) {
  final next = [...selected];
  if (!next.remove(kind)) next.add(kind);
  next.sort((a, b) => a.index.compareTo(b.index));
  return next;
}

/// Mutaxassislik kartochkalari — 3 ustunli to'r (dizayn E1.6 `Kasb/*`):
/// kategoriya rasmi, nomi va o'ng yuqorida belgi.
class SpecialtyTiles extends StatelessWidget {
  final List<ServiceKind> selected;
  final ValueChanged<List<ServiceKind>> onChanged;

  const SpecialtyTiles({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 20) / 3;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final kind in ServiceKind.values)
              SizedBox(
                width: width,
                child: _SpecialtyTile(
                  kind: kind,
                  selected: selected.contains(kind),
                  onTap: () => onChanged(toggleSpecialty(selected, kind)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  final ServiceKind kind;
  final bool selected;
  final VoidCallback onTap;

  const _SpecialtyTile({required this.kind, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 118,
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.07) : c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c.primary : c.border, width: selected ? 2 : 1.5),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: c.primary.withValues(alpha: 0.15),
                    offset: const Offset(0, 6),
                    blurRadius: 14,
                    spreadRadius: -4,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 16, 6, 12),
                child: Column(
                  children: [
                    CategoryImage(kind: kind, size: 54, radius: 12.4),
                    const SizedBox(height: 8),
                    Text(
                      kind.specialtyOf(context.lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? c.primary : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: selected
                  ? Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                      child: AppSvgIcon(context.appSvgs.check, size: 13, color: AppColors.cFFFFFF),
                    )
                  : Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.border, width: 1.5),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tajriba chiplari (bittasini tanlash) — ro'yxatdan o'tish (E1.6).
/// "Boshqa" bosilganda yillar kiritish oynasi ochiladi (E1.6b).
class ExperienceChips extends StatelessWidget {
  final ExperienceLevel value;
  final int? years;
  final void Function(ExperienceLevel level, int? years) onChanged;

  const ExperienceChips({super.key, required this.value, required this.onChanged, this.years});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final level in ExperienceLevel.values)
          AppChip(
            label: level == ExperienceLevel.custom && value == ExperienceLevel.custom && years != null
                ? s.years(years!)
                : s.experienceLabel(level),
            selected: level == value,
            onTap: () async {
              if (level != ExperienceLevel.custom) {
                onChanged(level, null);
                return;
              }
              final result = await ExperienceYearsSheet.show(context, initial: years);
              if (result != null) onChanged(ExperienceLevel.custom, result);
            },
          ),
      ],
    );
  }
}

/// "Tajriba (yil)" — yillar sonini kiritish oynasi (dizayn E1.6b / E8.2c).
class ExperienceYearsSheet extends StatefulWidget {
  final int? initial;

  const ExperienceYearsSheet({super.key, this.initial});

  static const int minYears = 1;
  static const int maxYears = 60;

  static Future<int?> show(BuildContext context, {int? initial}) =>
      showAppSheet<int>(context, builder: (_) => ExperienceYearsSheet(initial: initial));

  @override
  State<ExperienceYearsSheet> createState() => _ExperienceYearsSheetState();
}

class _ExperienceYearsSheetState extends State<ExperienceYearsSheet> {
  late final _controller = TextEditingController(text: widget.initial?.toString() ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _value {
    final v = int.tryParse(_controller.text);
    if (v == null || v < ExperienceYearsSheet.minYears || v > ExperienceYearsSheet.maxYears) return null;
    return v;
  }

  void _submit() {
    final v = _value;
    if (v != null) Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppSheetBody(
      title: s.experienceYearsTitle,
      subtitle: s.experienceYearsHint,
      gap: 16,
      children: [
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.primary, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              Text(
                s.yearUnit,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            AppSvgIcon(context.appSvgs.infoCircle, size: 14, color: c.textSecondary),
            const SizedBox(width: 6),
            Text(
              s.experienceYearsRule(ExperienceYearsSheet.minYears, ExperienceYearsSheet.maxYears),
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
        AppButton(
          label: s.save,
          height: 48,
          radius: 16,
          expand: true,
          onPressed: _value == null ? null : _submit,
        ),
      ],
    );
  }
}

/// Tajriba tanlovi natijasi.
class ExperienceChoice {
  final ExperienceLevel level;
  final int? years;

  const ExperienceChoice(this.level, this.years);
}

/// "Tajribani yangilang" oynasi (dizayn E8.2b): oraliqlar va "Qo'lda".
class ExperiencePickerSheet extends StatefulWidget {
  final ExperienceLevel current;
  final int? currentYears;

  const ExperiencePickerSheet({super.key, required this.current, this.currentYears});

  static Future<ExperienceChoice?> show(BuildContext context, ExperienceLevel current, {int? years}) =>
      showAppSheet<ExperienceChoice>(
        context,
        builder: (_) => ExperiencePickerSheet(current: current, currentYears: years),
      );

  @override
  State<ExperiencePickerSheet> createState() => _ExperiencePickerSheetState();
}

class _ExperiencePickerSheetState extends State<ExperiencePickerSheet> {
  late ExperienceLevel _level = widget.current;

  Future<void> _save() async {
    if (_level != ExperienceLevel.custom) {
      Navigator.of(context).pop(ExperienceChoice(_level, null));
      return;
    }
    final years = await ExperienceYearsSheet.show(context, initial: widget.currentYears);
    if (years != null && mounted) Navigator.of(context).pop(ExperienceChoice(ExperienceLevel.custom, years));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AppSheetBody(
      title: s.updateExperienceTitle,
      subtitle: s.updateExperienceHint,
      gap: 10,
      children: [
        for (final level in ExperienceLevel.values)
          _OptionRow(
            title: level == ExperienceLevel.custom ? s.manualEntry : s.experienceLabel(level),
            selected: level == _level,
            badge: level == widget.current && level != ExperienceLevel.custom ? s.currentBadge : null,
            trailingIcon: level == ExperienceLevel.custom ? context.appSvgs.pencilLine : null,
            onTap: () => setState(() => _level = level),
          ),
        const SizedBox(height: 4),
        SheetButtonsRow(
          left: AppButton(
            label: s.cancel,
            variant: AppButtonVariant.neutral,
            height: 48,
            radius: 14,
            onPressed: () => Navigator.of(context).pop(),
          ),
          right: AppButton(
            label: s.save,
            icon: context.appSvgs.check,
            height: 48,
            radius: 14,
            onPressed: _save,
          ),
        ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  final String title;
  final bool selected;
  final String? badge;
  final String? trailingIcon;
  final VoidCallback onTap;

  const _OptionRow({
    required this.title,
    required this.selected,
    required this.onTap,
    this.badge,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: selected ? c.primaryLight : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? c.primary : c.border, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? c.primary : c.border, width: selected ? 6 : 1.5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (badge != null)
                Text(
                  badge!,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: c.primary,
                  ),
                ),
              if (trailingIcon != null) AppSvgIcon(trailingIcon!, size: 18, color: c.hint),
            ],
          ),
        ),
      ),
    );
  }
}
