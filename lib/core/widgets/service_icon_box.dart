import '../../src.dart';

/// Xizmat yo'nalishining 3D ikonkasi och ko'k qutida (dizayn: 🚿 / 💡 bloki).
class ServiceIconBox extends StatelessWidget {
  final ServiceKind kind;
  final double size;
  final double radius;

  const ServiceIconBox({
    super.key,
    required this.kind,
    this.size = 44,
    this.radius = 12,
  });

  static String pngOf(BuildContext context, ServiceKind kind) {
    final p = context.appPngs;
    return switch (kind) {
      ServiceKind.plumbing => p.plumbing,
      ServiceKind.electrical => p.electrical,
      ServiceKind.appliances => p.appliances,
      ServiceKind.cleaning => p.cleaning,
      ServiceKind.repair => p.homeRepair,
      ServiceKind.disinfection => p.disinfection,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.18),
      decoration: BoxDecoration(
        color: context.color.primaryLight,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Image.asset(pngOf(context, kind), fit: BoxFit.contain),
    );
  }
}
