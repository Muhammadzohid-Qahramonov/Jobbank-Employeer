import '../../../../src.dart';

/// "Profilni tahrirlash" (dizayn E8.2).
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final MasterProfileEntity _initial = context.read<ProfileBloc>().state.profile;
  late final _about = TextEditingController(text: _initial.about);
  late List<ServiceKind> _specialties = _initial.specialties;
  late ExperienceLevel _experience = _initial.experience;
  late int _experienceYears = _initial.experienceYears;

  /// Tajriba o'zgartirildi — "Yangilandi — «Saqlash» bilan tasdiqlang" (E8.2d).
  bool _experienceChanged = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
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
    final bloc = context.read<ProfileBloc>()
      ..add(ProfileUpdated(_initial.copyWith(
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
    // API: await sl<ProfileRepository>().deleteAccount();
    if (confirmed && mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final saving = context.select<ProfileBloc, bool>(
      (b) => b.state.saveStatus == RequestStatus.loading,
    );
    return Scaffold(
      appBar: AppBar(title: Text(s.editProfile)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Center(
              child: GestureDetector(
                onTap: () => ImageSourceSheet.show(context, title: s.profilePhoto, showDelete: true, hints: false),
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 96,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          InitialsAvatar(name: _initial.fullName, size: 96, bordered: true),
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
            LockedField(
              label: s.fullNameLabel,
              value: _initial.fullName,
              icon: context.appSvgs.userRound,
              helper: s.verifiedByMyIdLocked,
              helperIcon: context.appSvgs.circleCheck,
              helperColor: c.success,
            ),
            const SizedBox(height: 18),
            LockedField(
              label: s.phoneNumber,
              value: PhoneUtils.pretty(_initial.phone),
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
