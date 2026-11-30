import 'package:flutter/services.dart';

import '../../../../src.dart';

/// SMS kod kataklari ([AppConstants.otpLength] ta) (dizayn E1.2): to'ldirilgani — och
/// ko'k, joriysi — ko'k hoshiya va kursor, bo'shi — oq.
///
/// Ustida ko'rinmas [TextField] — tizim klaviaturasi va SMS avto-to'ldirish ishlaydi.
class OtpBoxes extends StatefulWidget {
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;

  const OtpBoxes({super.key, required this.onCompleted, this.onChanged});

  @override
  State<OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<OtpBoxes> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final text = _controller.text;
    const length = AppConstants.otpLength;
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Stack(
        children: [
          ListenableBuilder(
            listenable: _focus,
            builder: (context, _) => Row(
              children: [
                for (var i = 0; i < length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _Box(
                      char: i < text.length ? text[i] : null,
                      active: _focus.hasFocus && i == text.length,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: length,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
                style: TextStyle(color: c.surface.withValues(alpha: 0)),
                onChanged: (value) {
                  setState(() {});
                  widget.onChanged?.call(value);
                  if (value.length == length) widget.onCompleted(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final String? char;
  final bool active;

  const _Box({required this.char, required this.active});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final filled = char != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? c.primaryLight : c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? c.primary : (filled ? c.primary.withValues(alpha: 0.4) : c.border),
          width: active ? 2 : 1,
        ),
      ),
      child: filled
          ? Text(
              char!,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            )
          : (active ? Container(width: 2, height: 24, color: c.primary) : null),
    );
  }
}
