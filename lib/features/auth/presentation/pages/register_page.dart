import '../../../../src.dart';

/// Ro'yxatdan o'tish — 4 bosqich (dizayn E1.3–E1.9):
/// 1) MyID orqali shaxsni tasdiqlash, 2) kasb va tajriba,
/// 3) ish hududi, 4) ish jadvali.
class RegisterPage extends StatelessWidget {
  /// Kirish sahifasida tasdiqlangan raqam va SMS kod.
  final RegisterArgs? args;

  const RegisterPage({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = sl<RegisterBloc>();
        final a = args;
        if (a != null) {
          bloc.add(RegisterChanged(RegistrationEntity(loginPhone: a.phone, smsCode: a.code)));
        }
        return bloc;
      },
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  RegisterBloc get _bloc => context.read<RegisterBloc>();

  void _update(RegistrationEntity draft) => _bloc.add(RegisterChanged(draft));

  void _back(int step) {
    if (step > 0) {
      _bloc.add(RegisterStepChanged(step - 1));
    } else {
      context.pop();
    }
  }

  /// MyID oynasini ochadi (E1.4) va natijani saqlaydi (E1.5).
  Future<void> _verifyWithMyId(RegistrationEntity draft) async {
    final ok = await MyIdScanPage.open(context);
    if (!ok || !mounted) return;
    if (StaticMode.enabled) {
      // STATIK: MyID'dan keladigan namuna ma'lumotlar.
      _update(draft.copyWith(
        person: const MyIdPersonEntity(
          fullName: 'Akmal Karimov',
          birthDate: '12.05.1993',
          phone: '+998 90 123 45 67',
        ),
      ));
      return;
    }
    // API: MyID SDK hali ulanmagan (swagger'da MyID endpointi yo'q) — F.I.Sh
    // vaqtincha qo'lda kiritiladi. SDK ulanganda shaxs ma'lumotlari MyID
    // javobidan olinadi.
    final name = await _FullNameSheet.show(context);
    if (name == null || !mounted) return;
    _update(draft.copyWith(
      person: MyIdPersonEntity(
        fullName: name,
        birthDate: '—',
        phone: PhoneUtils.pretty(draft.loginPhone),
      ),
    ));
  }

  /// Bosqichni tekshirib, keyingisiga o'tadi (oxirgisida — yuboradi).
  void _next(RegisterState state) {
    final s = context.s;
    final draft = state.draft;
    switch (state.step) {
      case 0:
        if (draft.person == null) {
          _verifyWithMyId(draft);
          return;
        }
      case 1:
        if (draft.specialties.isEmpty) {
          AppToast.warning(context, s.chooseSpecialty);
          return;
        }
        if (!draft.termsAccepted) {
          AppToast.warning(context, s.acceptTermsFirst);
          return;
        }
      case 2:
        if (draft.districts.isEmpty) {
          AppToast.warning(context, s.chooseDistrict);
          return;
        }
      default:
        if (!draft.days.any((d) => d.enabled)) {
          AppToast.warning(context, s.chooseWorkDay);
          return;
        }
        _bloc.add(const RegisterSubmitted());
        return;
    }
    FocusScope.of(context).unfocus();
    _bloc.add(RegisterStepChanged(state.step + 1));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return BlocConsumer<RegisterBloc, RegisterState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == RequestStatus.success) {
          // Mobil API yangi ustani darhol faollashtiradi (`is_verified = true`).
          context.go(StaticMode.enabled ? AppRoutes.reviewPending : AppRoutes.home);
        } else if (state.status == RequestStatus.failure) {
          AppToast.error(context, state.error ?? s.errorGeneric);
        }
      },
      builder: (context, state) {
        final step = state.step;
        final draft = state.draft;
        final titles = [s.identityTitle, s.register, s.workArea, s.workSchedule];
        final labels = ['MyID', s.professionAndExperience, s.workDistricts, s.workDaysAndHours];
        final needsMyId = step == 0 && draft.person == null;

        final Widget body = switch (step) {
          0 => draft.person == null ? const _MyIdIntro() : _MyIdConfirmed(person: draft.person!),
          1 => _ProfessionStep(draft: draft, onChanged: _update),
          2 => _AreaStep(draft: draft, onChanged: _update),
          _ => _ScheduleStep(draft: draft, onChanged: _update),
        };

        return PopScope(
          canPop: step == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back(step);
          },
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: UstaAppBar(
              title: Text(titles[step]),
              // Qadamlar orasida orqaga (birinchi qadamda — sahifadan chiqish).
              onBack: () => _back(step),
            ),
            body: ListView(
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
              children: [
                StepHeader(step: step + 1, total: RegisterBloc.stepsCount, label: labels[step]),
                SizedBox(height: step == 0 ? 18 : 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(key: ValueKey('$step-${draft.person != null}'), child: body),
                ),
              ],
            ),
            bottomNavigationBar: BottomActionBar(
              child: AppButton(
                label: needsMyId ? s.myIdVerifyButton : s.continueText,
                icon: context.appSvgs.arrowRight,
                expand: true,
                loading: state.status == RequestStatus.loading,
                onPressed: () => _next(state),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 1-qadam: MyID haqida (E1.3).
class _MyIdIntro extends StatelessWidget {
  const _MyIdIntro();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final steps = [
      (context.appSvgs.calling, s.myIdStep1),
      (context.appSvgs.scanFace, s.myIdStep2),
      (context.appSvgs.verified, s.myIdStep3),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Center(
          child: Container(
            width: 128,
            height: 128,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.primary.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: Container(
              width: 92,
              height: 92,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.c60A5FA, AppColors.c1D4ED8],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c1D4ED8.withValues(alpha: 0.30),
                    offset: const Offset(0, 10),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: AppSvgIcon(context.appSvgs.scanFace, size: 46, color: AppColors.cFFFFFF),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Center(child: MyIdBadge()),
        const SizedBox(height: 14),
        Text(
          s.myIdVerifyTitle,
          textAlign: TextAlign.center,
          style: context.appTextTheme.headlineMedium.copyWith(height: 24 / 20),
        ),
        const SizedBox(height: 18),
        _InfoListCard(
          children: [
            for (final (icon, text) in steps)
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
                    child: AppSvgIcon(icon, size: 18, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(text, style: context.appTextTheme.titleSmall.copyWith(fontSize: 14)),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// 1-qadam: MyID ma'lumotlari tasdiqlandi (E1.5).
class _MyIdConfirmed extends StatelessWidget {
  final MyIdPersonEntity person;

  const _MyIdConfirmed({required this.person});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final rows = [
      (context.appSvgs.userRound, s.fullNameLabel, person.fullName),
      (context.appSvgs.calendar, s.birthDate, person.birthDate),
      (context.appSvgs.calling, s.phoneNumber, PhoneUtils.display(person.phone)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: 116,
            height: 116,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.success.withValues(alpha: 0.10), shape: BoxShape.circle),
            child: Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4ADE80), AppColors.c16A34A],
                ),
              ),
              child: AppSvgIcon(context.appSvgs.check, size: 44, color: AppColors.cFFFFFF),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          s.identityConfirmed,
          textAlign: TextAlign.center,
          style: context.appTextTheme.headlineMedium.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 18),
        _InfoListCard(
          verticalPadding: 12,
          children: [
            for (final (icon, label, value) in rows)
              Row(
                children: [
                  AppSvgIcon(icon, size: 20, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Text(value, style: context.appTextTheme.titleSmall.copyWith(fontSize: 15)),
                      ],
                    ),
                  ),
                  AppSvgIcon(context.appSvgs.verified, size: 18, color: c.success),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Bo'luvchi chiziqlar bilan ro'yxat kartasi (radius 18, chap/o'ng 16).
class _InfoListCard extends StatelessWidget {
  final List<Widget> children;
  final double verticalPadding;

  const _InfoListCard({required this.children, this.verticalPadding = 11});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
            Padding(padding: EdgeInsets.symmetric(vertical: verticalPadding), child: children[i]),
          ],
        ],
      ),
    );
  }
}

/// 2-qadam: kasb va tajriba (E1.6, "Boshqa" — E1.6b).
class _ProfessionStep extends StatelessWidget {
  final RegistrationEntity draft;
  final ValueChanged<RegistrationEntity> onChanged;

  const _ProfessionStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (draft.person != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.success.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.success.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                GradientAvatar(name: draft.person!.fullName, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        draft.person!.fullName,
                        style: context.appTextTheme.titleSmall.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          AppSvgIcon(context.appSvgs.verified, size: 14, color: c.success),
                          const SizedBox(width: 4),
                          Text(
                            s.verifiedByMyId,
                            style: context.appTextTheme.caption.copyWith(
                              color: c.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                '${s.specialty} *',
                style: context.appTextTheme.titleSmall.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            if (draft.specialties.isNotEmpty)
              Text(
                s.selectedCount(draft.specialties.length),
                style: context.appTextTheme.labelLarge.copyWith(fontSize: 13, color: c.primary),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          s.chooseOneOrMoreDirections,
          style: context.appTextTheme.caption.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        SpecialtyTiles(
          selected: draft.specialties,
          onChanged: (v) => onChanged(draft.copyWith(specialties: v)),
        ),
        const SizedBox(height: 16),
        FieldLabel(label: s.experience),
        const SizedBox(height: 8),
        ExperienceChips(
          value: draft.experience,
          years: draft.experienceYears,
          // `experienceYears` ni null qilish uchun to'liq qayta yaratiladi —
          // kirish raqami va `register_token` saqlanib qolishi shart.
          onChanged: (level, years) => onChanged(RegistrationEntity(
            loginPhone: draft.loginPhone,
            smsCode: draft.smsCode,
            person: draft.person,
            specialties: draft.specialties,
            experience: level,
            experienceYears: years,
            termsAccepted: draft.termsAccepted,
            regionSlug: draft.regionSlug,
            districts: draft.districts,
            days: draft.days,
          )),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(draft.copyWith(termsAccepted: !draft.termsAccepted)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCheckbox(
                value: draft.termsAccepted,
                size: 22,
                onChanged: (v) => onChanged(draft.copyWith(termsAccepted: v)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${s.termsPrefix} '),
                      TextSpan(
                        text: s.termsLink,
                        style: TextStyle(color: c.primary, fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: ' ${s.termsSuffix}'),
                    ],
                  ),
                  style: context.appTextTheme.bodyMedium.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 3-qadam: ish hududi (E1.7 + viloyat oynasi E1.8).
class _AreaStep extends StatelessWidget {
  final RegistrationEntity draft;
  final ValueChanged<RegistrationEntity> onChanged;

  const _AreaStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.registerAreaHint,
          style: context.appTextTheme.bodyMedium.copyWith(color: context.color.textSecondary),
        ),
        const SizedBox(height: 16),
        RegionPickerField(
          regionSlug: draft.regionSlug,
          onChanged: (slug) => onChanged(draft.copyWith(regionSlug: slug)),
        ),
        const SizedBox(height: 20),
        DistrictsChecklist(
          selected: draft.districts,
          onChanged: (list) => onChanged(draft.copyWith(districts: list)),
        ),
      ],
    );
  }
}

/// 4-qadam: ish jadvali (E1.9, vaqt oynasi — E1.9b).
class _ScheduleStep extends StatelessWidget {
  final RegistrationEntity draft;
  final ValueChanged<RegistrationEntity> onChanged;

  const _ScheduleStep({required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.scheduleWeekHint,
          style: context.appTextTheme.bodyMedium.copyWith(color: context.color.textSecondary),
        ),
        const SizedBox(height: 14),
        ScheduleDaysCard(
          days: draft.days,
          chevrons: true,
          applyAllLabel: s.applyToAllDays,
          onChanged: (days) => onChanged(draft.copyWith(days: days)),
        ),
        const SizedBox(height: 14),
        InfoBanner(text: s.outsideScheduleHint),
      ],
    );
  }
}

/// F.I.Sh ni kiritish oynasi (MyID SDK ulanmaguncha).
class _FullNameSheet extends StatefulWidget {
  const _FullNameSheet();

  static Future<String?> show(BuildContext context) =>
      showAppSheet<String>(context, builder: (_) => const _FullNameSheet());

  @override
  State<_FullNameSheet> createState() => _FullNameSheetState();
}

class _FullNameSheetState extends State<_FullNameSheet> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final valid = _name.text.trim().split(RegExp(r'\s+')).where((p) => p.length > 1).length >= 2;
    return AppSheetBody(
      title: s.fullNameLabel,
      subtitle: s.fullNameSheetHint,
      gap: 16,
      children: [
        AppTextField(
          controller: _name,
          label: s.fullNameLabel,
          hint: 'Akmal Karimov',
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
        ),
        AppButton(
          label: s.continueText,
          icon: context.appSvgs.check,
          height: 48,
          expand: true,
          onPressed: valid ? () => Navigator.of(context).pop(_name.text.trim()) : null,
        ),
      ],
    );
  }
}
