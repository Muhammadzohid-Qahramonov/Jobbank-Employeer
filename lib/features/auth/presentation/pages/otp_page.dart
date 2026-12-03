import 'dart:async';

import '../../../../src.dart';

/// SMS kod sahifasi argumentlari.
class OtpArgs {
  final String phone;

  /// Raqam ro'yxatdan o'tmagan — kod ro'yxatdan o'tishda ishlatiladi.
  final bool isNewUser;

  const OtpArgs({required this.phone, this.isNewUser = false});
}

/// Ro'yxatdan o'tish sahifasi argumentlari: tasdiqlangan raqam va
/// `register_token` (`POST /auth/verify-code` javobi).
class RegisterArgs {
  final String phone;
  final String code;

  const RegisterArgs({required this.phone, required this.code});
}

/// "Tasdiqlash" — SMS kodni kiritish (dizayn E1.2).
class OtpPage extends StatelessWidget {
  final String phone;
  final bool isNewUser;

  const OtpPage({super.key, required this.phone, this.isNewUser = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginBloc>(),
      child: _OtpView(phone: phone, isNewUser: isNewUser),
    );
  }
}

class _OtpView extends StatefulWidget {
  final String phone;
  final bool isNewUser;

  const _OtpView({required this.phone, required this.isNewUser});

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  Timer? _timer;
  int _secondsLeft = AppConstants.otpResendSeconds;
  String _code = '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = AppConstants.otpResendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft <= 1) {
          _secondsLeft = 0;
          timer.cancel();
        } else {
          _secondsLeft--;
        }
      });
    });
  }

  void _verify([String? code]) {
    final value = code ?? _code;
    if (value.length < AppConstants.otpLength) return;
    _code = value;
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(LoginCodeSubmitted(widget.phone, value, isNewUser: widget.isNewUser));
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
        } else if (state.step == LoginStep.verified) {
          if (state.isNewUser) {
            context.pushReplacement(
              AppRoutes.register,
              extra: RegisterArgs(phone: widget.phone, code: state.registerToken),
            );
          } else {
            context.go(AppRoutes.home);
          }
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: UstaAppBar(title: Text(s.confirmation)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(24, 24 + UstaAppBar.topInset(context), 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
                child: AppSvgIcon(context.appSvgs.message, size: 32, color: c.primary),
              ),
            ),
            const SizedBox(height: 20),
            Text(s.enterSmsCode, style: context.appTextTheme.headlineLarge),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: [
                  // Dizayn E1.2: raqam yashirilgan — "+998*******67".
                  TextSpan(text: _maskedPhone(widget.phone)),
                  TextSpan(text: ' ${s.codeSentSuffix}'),
                ],
              ),
              style: context.appTextTheme.bodyMedium.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            OtpBoxes(
              onChanged: (v) => setState(() => _code = v),
              onCompleted: _verify,
            ),
            const SizedBox(height: 18),
            Center(
              child: _secondsLeft > 0
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppSvgIcon(context.appSvgs.timeCircle, size: 16, color: c.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          '${s.resendCodeIn} ',
                          style: context.appTextTheme.bodyMedium.copyWith(color: c.textSecondary),
                        ),
                        Text(
                          s.mmss(_secondsLeft),
                          style: context.appTextTheme.textNavigation,
                        ),
                      ],
                    )
                  : GestureDetector(
                      onTap: () {
                        context.read<LoginBloc>().add(LoginCodeRequested(widget.phone, register: widget.isNewUser));
                        setState(_startTimer);
                      },
                      child: Text(s.resendCode, style: context.appTextTheme.textNavigation),
                    ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<LoginBloc, LoginState>(
                builder: (context, state) => AppButton(
                  label: s.confirm,
                  expand: true,
                  height: 52,
                  loading: state.status == RequestStatus.loading,
                  onPressed: _code.length == AppConstants.otpLength ? () => _verify() : null,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(s.changeNumber),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "+998901234567" → "+998*******67".
String _maskedPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  final last = digits.length >= 2 ? digits.substring(digits.length - 2) : digits;
  return '+998*******$last';
}
