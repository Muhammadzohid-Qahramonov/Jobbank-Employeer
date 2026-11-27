import '../../src.dart';

/// 5 ta yulduz (baho ko'rsatish).
class RatingStars extends StatelessWidget {
  final int value;
  final double size;
  final double spacing;

  const RatingStars({super.key, required this.value, this.size = 14, this.spacing = 3});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Padding(
            padding: EdgeInsets.only(right: i < 5 ? spacing : 0),
            child: AppSvgIcon(
              context.appSvgs.starBold,
              size: size,
              color: i <= value ? c.warning : c.border,
            ),
          ),
      ],
    );
  }
}
