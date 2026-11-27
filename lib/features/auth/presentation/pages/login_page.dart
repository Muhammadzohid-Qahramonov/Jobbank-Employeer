import '../../../../src.dart';

/// "Kirish" (dizayn E1.1).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginBloc>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(LoginCodeRequested(_phone.text));
  }

  /// "Ro'yxatdan o'tish": raqamga ro'yxatdan o'tish kodi yuboriladi
  /// (statik rejimda — darhol ro'yxatdan o'tish sahifasi).
  void _register() {
    if (StaticMode.enabled) {
      context.push(AppRoutes.register);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppToast.info(context, context.s.enterPhoneToRegister);
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(LoginCodeRequested(_phone.text, register: true));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == RequestStatus.failure) {
          AppToast.error(context, state.error ?? s.errorGeneric);
        } else if (state.step == LoginStep.codeSent) {
          context.push(AppRoutes.otp, extra: OtpArgs(phone: state.phone, isNewUser: state.isNewUser));
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _BrandHeader(),
                        const SizedBox(height: 48),
                        Text(s.login, style: context.appTextTheme.displaySmall),
                        const SizedBox(height: 8),
                        Text(
                          s.loginHint,
                          style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
                        ),
                        const SizedBox(height: 20),
                        PhoneField(
                          controller: _phone,
                          label: s.phoneNumber,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 16),
                        BlocBuilder<LoginBloc, LoginState>(
                          builder: (context, state) => AppButton(
                            label: s.getCode,
                            icon: context.appSvgs.arrowRight,
                            expand: true,
                            height: 52,
                            loading: state.status == RequestStatus.loading,
                            onPressed: _submit,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              Text(
                                '${s.notRegisteredYet} ',
                                style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
                              ),
                              GestureDetector(
                                onTap: _register,
                                child: Text(
                                  s.register,
                                  style: context.appTextTheme.textNavigation,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.termsNote,
                          textAlign: TextAlign.center,
                          style: context.appTextTheme.caption.copyWith(color: c.hint),
                        ),
                      ],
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

/// Logo, "Jobbank Usta" va "Ustalar va mutaxassislar uchun" yorlig'i.
class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      children: [
        SvgPicture.asset(context.appPngs.logoMark, width: 72, height: 72),
        const SizedBox(height: 16),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Job'),
              TextSpan(text: 'bank', style: TextStyle(color: c.primary)),
              const TextSpan(text: ' Usta'),
            ],
          ),
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: c.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            s.forMasters,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.primary,
            ),
          ),
        ),
      ],
    );
  }
}
