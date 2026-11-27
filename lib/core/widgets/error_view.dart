import '../../src.dart';

/// Xatolik holati (dizayn 9.2): kulrang doira ichida "bulut" ikonkasi,
/// sarlavha, izoh va "Qayta urinish" tugmasi.
///
/// [message] internet xatosi bo'lsa — "Internet aloqasi yo'q" sarlavhasi
/// avtomatik qo'yiladi; aks holda sarlavha "Xatolik yuz berdi", matn —
/// [message].
class ErrorView extends StatelessWidget {
  final String message;
  final String? title;
  final VoidCallback? onRetry;

  const ErrorView({super.key, required this.message, this.title, this.onRetry});

  bool get _isNetwork =>
      message == const NetworkFailure().message ||
      message.toLowerCase().contains('internet');

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final network = _isNetwork;
    final heading = title ?? (network ? s.noInternetTitle : s.errorGeneric);
    final text = network ? s.noInternetText : message;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.surfaceSecondary,
                shape: BoxShape.circle,
              ),
              child: AppSvgIcon(
                context.appSvgs.cloudDisabled,
                size: 56,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              heading,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                height: 29 / 22,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            if (text != heading) ...[
              const SizedBox(height: 16),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textSecondary),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              AppButton.tonal(
                label: s.retry,
                icon: context.appSvgs.refresh,
                expand: false,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
