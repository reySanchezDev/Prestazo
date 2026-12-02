part of 'clean_premium_nav_bar.dart';

class _PulsePainter extends CustomPainter {
  _PulsePainter({
    required this.center,
    required this.radius1,
    required this.opacity1,
    required this.radius2,
    required this.opacity2,
    required this.primaryColor,
    required this.accentColor,
  });

  final Offset center;
  final double radius1;
  final double opacity1;
  final double radius2;
  final double opacity2;
  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity1 > 0) {
      canvas.drawCircle(
        center,
        radius1,
        Paint()..color = primaryColor.withValues(alpha: opacity1),
      );
    }
    if (opacity2 > 0) {
      canvas.drawCircle(
        center,
        radius2,
        Paint()..color = accentColor.withValues(alpha: opacity2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PulsePainter oldDelegate) => true;
}

/// Modelo para los items de navegación.
class CleanNavItem {
  /// Crea un item.
  const CleanNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  /// Icono en estado inactivo.
  final IconData icon;

  /// Icono en estado activo.
  final IconData activeIcon;

  /// Etiqueta de texto del item.
  final String label;
}
