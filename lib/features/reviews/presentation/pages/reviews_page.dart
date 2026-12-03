import '../../../../src.dart';

/// "Reyting va sharhlar" (dizayn E7.1).
class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReviewsBloc>()..add(const ReviewsStarted()),
      child: const _ReviewsView(),
    );
  }
}

class _ReviewsView extends StatefulWidget {
  const _ReviewsView();

  @override
  State<_ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<_ReviewsView> {
  /// Pastga tortib yangilash — `GET /provider/reviews` + `summary`.
  Future<void> _refresh() => RefreshSignal.run(
        (done) => context.read<ReviewsBloc>().add(ReviewsStarted(silent: true, done: done)),
      );

  Future<void> _reply(ReviewEntity review) async {
    final bloc = context.read<ReviewsBloc>();
    final text = await ReplySheet.show(context, review);
    if (text == null) return;
    // Javob darhol kartada "yuborilmoqda" holatida ko'rinadi.
    bloc.add(ReviewReplied(review.id, text));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(s.ratingAndReviews)),
      body: BlocBuilder<ReviewsBloc, ReviewsState>(
        builder: (context, state) {
          final summary = state.summary;
          if (summary == null) {
            if (state.status == RequestStatus.failure) {
              return AppRefresh.fill(
                onRefresh: _refresh,
                child: ErrorView(
                  message: state.error ?? s.errorGeneric,
                  onRetry: () => context.read<ReviewsBloc>().add(const ReviewsStarted()),
                ),
              );
            }
            return const BelowAppBar(child: ReviewsSkeleton());
          }
          final reviews = summary.reviews;
          return AppRefresh(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
              children: [
                RatingSummaryCard(summary: summary),
                const SizedBox(height: 14),
                if (summary.tags.isNotEmpty) ...[
                  Text(s.whatClientsLiked, style: context.appTextTheme.titleMedium.copyWith(fontSize: 15)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final tag in summary.tags) ReviewTagChip(tag: tag)],
                  ),
                  const SizedBox(height: 14),
                ],
                if (reviews.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: EmptyView(icon: context.appSvgs.star, title: s.noReviews),
                  )
                else
                  for (final review in reviews) ...[
                    ReviewCard(
                      review: review,
                      onReply: () => _reply(review),
                      onRetry: () => context.read<ReviewsBloc>().add(ReviewReplied(review.id, review.reply ?? '')),
                    ),
                    const SizedBox(height: 14),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}
