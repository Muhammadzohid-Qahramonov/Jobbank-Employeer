import '../../../../src.dart';

/// Reyting xulosasi: katta raqam, yulduzlar va 5→1 taqsimot (dizayn E7.1).
class RatingSummaryCard extends StatelessWidget {
  final RatingSummaryEntity summary;

  const RatingSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final max = summary.distribution.values.fold<int>(1, (m, v) => v > m ? v : m);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text(
                  summary.average.toStringAsFixed(1),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 40,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                RatingStars(value: summary.average.round(), size: 16),
                const SizedBox(height: 6),
                Text(s.ratingsCount(summary.total), style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 12,
                          child: Text(
                            '$star',
                            style: context.appTextTheme.labelMedium.copyWith(color: c.textSecondary),
                          ),
                        ),
                        const SizedBox(width: 4),
                        AppSvgIcon(context.appSvgs.starBold, size: 12, color: c.warning),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: (summary.distribution[star] ?? 0) / max,
                              minHeight: 6,
                              backgroundColor: c.surfaceSecondary,
                              color: c.warning,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 26,
                          child: Text(
                            '${summary.distribution[star] ?? 0}',
                            textAlign: TextAlign.right,
                            style: context.appTextTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "⚡ Tez keldi 86" tegi.
class ReviewTagChip extends StatelessWidget {
  final ReviewTagEntity tag;

  const ReviewTagChip({super.key, required this.tag});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '${tag.emoji} ${tag.title}  '),
            TextSpan(
              text: '${tag.count}',
              style: TextStyle(color: c.primary, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ],
        ),
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
      ),
    );
  }
}

/// Sharh kartasi: mijoz, baho, matn va javob (dizayn E7.1).
class ReviewCard extends StatelessWidget {
  final ReviewEntity review;
  final VoidCallback? onReply;

  /// Yuborilmagan javobni qayta yuborish.
  final VoidCallback? onRetry;

  const ReviewCard({super.key, required this.review, this.onReply, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final sending = review.replyStatus == ReplyStatus.sending;
    final failed = review.replyStatus == ReplyStatus.failed;
    return AppCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InitialsAvatar(name: review.clientName, size: 44, imageUrl: review.clientAvatar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.clientName, style: context.appTextTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${s.relativeDay(review.date)} · ${review.serviceTitle}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTextTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              RatingStars(value: review.rating, size: 15),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(review.text, style: context.appTextTheme.bodyMedium),
          ],
          // Mijoz biriktirgan rasmlar — bosilsa to'liq ekranda.
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            ReviewImages(urls: review.images),
          ],
          const SizedBox(height: 12),
          if (review.reply != null)
            GestureDetector(
              // Yuborilmagan javobni bosib tahrirlash mumkin.
              onTap: failed ? onReply : null,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: sending ? 0.7 : 1,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.surfaceSecondary,
                    borderRadius: BorderRadius.circular(12),
                    border: failed ? Border.all(color: c.danger.withValues(alpha: 0.5)) : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppSvgIcon(context.appSvgs.sendBold, size: 16, color: c.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.yourReply,
                              style: context.appTextTheme.labelMedium.copyWith(color: c.primary),
                            ),
                          ),
                          // Yuborilmoqda — soat, yuborilmadi — ogohlantirish.
                          if (sending)
                            AppSvgIcon(context.appSvgs.timeCircle, size: 14, color: c.hint)
                          else if (failed)
                            AppSvgIcon(context.appSvgs.dangerBold, size: 14, color: c.danger),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(review.reply!, style: context.appTextTheme.caption.copyWith(fontSize: 13)),
                      if (sending) ...[
                        const SizedBox(height: 6),
                        Text(s.sending, style: context.appTextTheme.bodySmall.copyWith(fontSize: 11, color: c.hint)),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: onReply,
              child: Row(
                children: [
                  AppSvgIcon(context.appSvgs.chat, size: 16, color: c.primary),
                  const SizedBox(width: 6),
                  Text(s.writeReply, style: context.appTextTheme.textNavigation.copyWith(fontSize: 13)),
                ],
              ),
            ),
          if (failed) ...[
            const SizedBox(height: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRetry,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${review.replyError ?? s.messageNotSent} · '),
                    TextSpan(text: s.retry, style: TextStyle(fontWeight: FontWeight.w700, color: c.primary)),
                  ],
                ),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500,
                  color: c.danger,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sharhdagi rasmlar qatori (64×64), bosilsa — to'liq ekranli ko'rish.
class ReviewImages extends StatelessWidget {
  final List<String> urls;
  final double size;

  const ReviewImages({super.key, required this.urls, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final cache = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) => GestureDetector(
          onTap: () => ImageViewer.show(context, urls, index: i),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: urls[i],
              width: size,
              height: size,
              memCacheWidth: cache,
              fit: BoxFit.cover,
              placeholder: (_, __) => ColoredBox(color: c.surfaceSecondary),
              errorWidget: (_, __, ___) => Container(
                color: c.surfaceSecondary,
                alignment: Alignment.center,
                child: AppSvgIcon(context.appSvgs.image, size: 22, color: c.hint),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Sharhga javob" oynasi (dizayn E10.8). Yozilgan javob matnini qaytaradi.
class ReplySheet extends StatefulWidget {
  final ReviewEntity review;

  const ReplySheet({super.key, required this.review});

  static const int maxLength = 300;

  static Future<String?> show(BuildContext context, ReviewEntity review) =>
      showAppSheet<String>(context, builder: (_) => ReplySheet(review: review));

  @override
  State<ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<ReplySheet> {
  late final _controller = TextEditingController(text: widget.review.reply ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final review = widget.review;
    TextStyle style(double size, FontWeight weight, Color color, [double? height]) => TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: size,
          height: height,
          fontWeight: weight,
          color: color,
        );
    return AppSheetBody(
      title: s.replyToReview,
      gap: 12,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InitialsAvatar(name: review.clientName, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      review.clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style(13, FontWeight.w600, c.textPrimary),
                    ),
                  ),
                  RatingStars(value: review.rating, size: 12, spacing: 2),
                ],
              ),
              if (review.text.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '«${review.text}»',
                  style: style(13, FontWeight.w400, c.textSecondary, 18 / 13),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.primary, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                minLines: 2,
                maxLines: 5,
                maxLength: ReplySheet.maxLength,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                style: style(15, FontWeight.w500, c.textPrimary, 21 / 15),
                decoration: InputDecoration(
                  hintText: s.replyHint,
                  isDense: true,
                  filled: false,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_controller.text.characters.length} / ${ReplySheet.maxLength}',
                  style: style(11, FontWeight.w500, c.hint),
                ),
              ),
            ],
          ),
        ),
        Text(s.replyVisibleHint, style: style(12, FontWeight.w400, c.hint)),
        AppButton(
          label: s.send,
          icon: context.appSvgs.sendBold,
          height: 52,
          expand: true,
          onPressed: _controller.text.trim().isEmpty ? null : _send,
        ),
      ],
    );
  }
}
