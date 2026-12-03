import '../../../../src.dart';

/// "Profilni tahrirlash" (dizayn E8.2).
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _fullName = TextEditingController();
  final _about = TextEditingController();
  List<ServiceKind> _specialties = const [];
  ExperienceLevel _experience = ExperienceLevel.oneToThree;
  int _experienceYears = 0;

  /// Maydonlar profil bilan to'ldirilganmi (profil hali yuklanmagan bo'lishi mumkin).
  bool _seeded = false;

  /// Avatar yuklanmoqda / o'chirilmoqda.
  bool _avatarBusy = false;

  /// Tajriba o'zgartirildi — "Yangilandi — «Saqlash» bilan tasdiqlang" (E8.2d).
  bool _experienceChanged = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProfileBloc>();
    if (bloc.state.profile.fullName.isNotEmpty) _seed(bloc.state.profile);
    // Eng so'nggi ma'lumot uchun profil qayta o'qiladi (`GET /provider/profile`).
    bloc.add(const ProfileStarted(silent: true));
  }

  void _seed(MasterProfileEntity profile) {
    _fullName.text = profile.fullName;
    _about.text = profile.about;
    _specialties = profile.specialties;
    _experience = profile.experience;
    _experienceYears = profile.experienceYears;
    _seeded = true;
  }

  @override
  void dispose() {
    _fullName.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final s = context.s;
    if (_specialties.isEmpty) {
      AppToast.warning(context, s.chooseSpecialty);
      return;
    }
    final current = context.read<ProfileBloc>().state.profile;
    final bloc = context.read<ProfileBloc>()
      ..add(ProfileUpdated(current.copyWith(
        // MyID bilan tasdiqlangan F.I.Sh o'zgarmaydi.
        fullName: current.verified ? current.fullName : _fullName.text.trim(),
        specialties: _specialties,
        experience: _experience,
        experienceYears: _experienceYears,
        about: _about.text.trim(),
      )));
    final state = await bloc.stream.firstWhere((st) => st.saveStatus != RequestStatus.loading);
    if (!mounted) return;
    if (state.saveStatus == RequestStatus.success) {
      AppToast.success(context, s.profileSaved);
      context.pop();
    } else {
      AppToast.error(context, state.error ?? s.errorGeneric);
    }
  }

  /// Profil rasmi (dizayn E10.9): suratga olish, galereya yoki o'chirish.
  Future<void> _changeAvatar() async {
    if (_avatarBusy) return;
    final s = context.s;
    final bloc = context.read<ProfileBloc>();
    final choice = await ImageSourceSheet.show(
      context,
      title: s.profilePhoto,
      showDelete: bloc.state.profile.hasAvatar,
      hints: false,
    );
    if (choice == null || !mounted) return;
    final repository = sl<ProfileRepository>();
    String? path;
    if (choice != ImageSourceChoice.delete) {
      // Server 5 MB gacha qabul qiladi va o'zi 1024 px ga kichraytiradi.
      final file = await sl<ImagePickerService>().pickImage(
        camera: choice == ImageSourceChoice.camera,
        quality: 85,
        maxWidth: 1024,
      );
      if (file == null || !mounted) return;
      path = file.path;
    }
    setState(() => _avatarBusy = true);
    final result = path == null ? await repository.deleteAvatar() : await repository.uploadAvatar(path);
    if (!mounted) return;
    setState(() => _avatarBusy = false);
    result.fold(
      (failure) => AppToast.error(context, failure.message),
      (profile) {
        bloc.add(ProfileChanged(profile));
        AppToast.success(context, choice == ImageSourceChoice.delete ? s.photoDeleted : s.photoUpdated);
      },
    );
  }

  /// "Tajribani yangilang" (dizayn E8.2b / E8.2c).
  Future<void> _pickExperience() async {
    final choice = await ExperiencePickerSheet.show(context, _experience, years: _experienceYears);
    if (choice == null || !mounted) return;
    setState(() {
      _experience = choice.level;
      if (choice.years != null) _experienceYears = choice.years!;
      _experienceChanged = true;
    });
    final s = context.s;
    AppToast.success(context, s.experienceSetTo(s.experienceValue(_experience, _experienceYears)));
  }

  Future<void> _deleteAccount() async {
    final s = context.s;
    // "Akkauntni o'chirasizmi?" (dizayn E9.8) — belgilash qutisi bilan.
    final confirmed = await AppDialog.confirm(
      context,
      icon: context.appSvgs.dangerBold,
      tone: DialogTone.danger,
      title: s.deleteAccountTitle,
      message: s.deleteAccountConfirm,
      acknowledge: s.deleteAccountAck,
      confirmLabel: s.delete,
      confirmVariant: AppButtonVariant.dangerSolid,
    );
    if (!confirmed || !mounted) return;
    final auth = sl<AuthRepository>();
    if (StaticMode.enabled) {
      context.go(AppRoutes.login);
      return;
    }
    // `POST /provider/account/send-code` → SMS kod → `DELETE /provider/account {code}`.
    final sent = await auth.sendDeleteAccountCode();
    if (!mounted) return;
    final sendError = sent.fold((f) => f.message, (_) => null);
    if (sendError != null) {
      AppToast.error(context, sendError);
      return;
    }
    final code = await _DeleteCodeSheet.show(context);
    if (code == null || !mounted) return;
    final result = await auth.deleteAccount(code);
    if (!mounted) return;
    result.fold(
      (failure) => AppToast.error(context, failure.message),
      (_) => context.go(AppRoutes.login),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final saving = context.select<ProfileBloc, bool>(
      (b) => b.state.saveStatus == RequestStatus.loading,
    );
    final profile = context.select<ProfileBloc, MasterProfileEntity>((b) => b.state.profile);
    if (!_seeded && profile.fullName.isNotEmpty) _seed(profile);
    if (!_seeded) {
      final failed = context.select<ProfileBloc, String?>(
        (b) => b.state.status == RequestStatus.failure ? (b.state.error ?? s.errorGeneric) : null,
      );
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: UstaAppBar(title: Text(s.editProfile)),
        body: BelowAppBar(
          child: failed == null
              ? const Center(child: CircularProgressIndicator())
              : ErrorView(
                  message: failed,
                  onRetry: () => context.read<ProfileBloc>().add(const ProfileStarted()),
                ),
        ),
      );
    }
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.editProfile)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16 + UstaAppBar.topInset(context), 16, 24),
          children: [
            Center(
              child: GestureDetector(
                onTap: _changeAvatar,
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 96,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          InitialsAvatar(
                            name: profile.fullName,
                            size: 96,
                            bordered: true,
                            imageUrl: profile.avatarUrl,
                          ),
                          if (_avatarBusy)
                            Positioned.fill(
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  shape: BoxShape.circle,
                                ),
                                child: const SizedBox.square(
                                  dimension: 26,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.cFFFFFF),
                                ),
                              ),
                            ),
                          Positioned(
                            right: -2,
                            bottom: 2,
                            child: Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.background, width: 2.5),
                              ),
                              child: AppSvgIcon(context.appSvgs.camera, size: 15, color: AppColors.cFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.changePhoto,
                      style: context.appTextTheme.textNavigation.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // MyID bilan tasdiqlangan bo'lsa F.I.Sh qulflangan, aks holda tahrirlanadi.
            if (profile.verified)
              LockedField(
                label: s.fullNameLabel,
                value: profile.fullName,
                icon: context.appSvgs.userRound,
                helper: s.verifiedByMyIdLocked,
                helperIcon: context.appSvgs.verified,
                helperColor: c.success,
              )
            else
              AppTextField(
                controller: _fullName,
                label: s.fullNameLabel,
                hint: s.fullNameHint,
                requiredMark: true,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().length < 3) ? s.requiredField : null,
              ),
            const SizedBox(height: 18),
            LockedField(
              label: s.phoneNumber,
              value: PhoneUtils.pretty(profile.phone),
              icon: context.appSvgs.calling,
            ),
            const SizedBox(height: 18),
            FieldLabel(label: s.specialty),
            const SizedBox(height: 10),
            SpecialtyChips(
              selected: _specialties,
              onChanged: (v) => setState(() => _specialties = v),
            ),
            const SizedBox(height: 18),
            _ExperienceField(
              value: s.experienceValue(_experience, _experienceYears),
              changed: _experienceChanged,
              onTap: _pickExperience,
            ),
            const SizedBox(height: 18),
            AppTextField(
              controller: _about,
              label: s.aboutMe,
              hint: s.aboutMeHint,
              maxLines: 4,
            ),
            const SizedBox(height: 24),
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: c.danger),
                onPressed: _deleteAccount,
                icon: AppSvgIcon(context.appSvgs.delete, size: 20, color: c.danger),
                label: Text(
                  s.deleteAccount,
                  style: context.appTextTheme.labelLarge.copyWith(color: c.danger),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: s.save,
          icon: context.appSvgs.check,
          expand: true,
          height: 52,
          loading: saving,
          onPressed: _save,
        ),
      ),
    );
  }
}

/// "Tajriba" maydoni: o'zgartirilganda yashil hoshiya va izoh (dizayn E8.2d).
class _ExperienceField extends StatelessWidget {
  final String value;
  final bool changed;
  final VoidCallback onTap;

  const _ExperienceField({required this.value, required this.changed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: s.experience),
        const SizedBox(height: 8),
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: changed ? c.success : c.border, width: changed ? 1.5 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    AppSvgIcon(context.appSvgs.timeCircle, size: 20, color: c.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(value, style: AppTextField.inputStyle(context))),
                    AppSvgIcon(context.appSvgs.chevronDown, size: 20, color: c.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (changed) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              AppSvgIcon(context.appSvgs.circleCheck, size: 14, color: c.success),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.updatedConfirmWithSave,
                  style: context.appTextTheme.caption.copyWith(color: c.success, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Akkauntni o'chirish uchun SMS kod oynasi.
class _DeleteCodeSheet extends StatefulWidget {
  const _DeleteCodeSheet();

  static Future<String?> show(BuildContext context) =>
      showAppSheet<String>(context, builder: (_) => const _DeleteCodeSheet());

  @override
  State<_DeleteCodeSheet> createState() => _DeleteCodeSheetState();
}

class _DeleteCodeSheetState extends State<_DeleteCodeSheet> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AppSheetBody(
      title: s.enterSmsCode,
      subtitle: s.deleteAccountCodeHint,
      gap: 16,
      children: [
        OtpBoxes(
          onChanged: (v) => setState(() => _code = v),
          onCompleted: (v) => setState(() => _code = v),
        ),
        AppButton(
          label: s.delete,
          icon: context.appSvgs.trash,
          variant: AppButtonVariant.dangerSolid,
          height: 48,
          expand: true,
          onPressed: _code.length == AppConstants.otpLength ? () => Navigator.of(context).pop(_code) : null,
        ),
      ],
    );
  }
}
