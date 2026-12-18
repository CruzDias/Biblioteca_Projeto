import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Logótipo da app: um quadrado de barro com um livro aberto (só símbolo,
/// como no Figma). Desenhado em código para não depender de ficheiros.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Biblioteca Municipal',
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    // Fundo arredondado.
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.22)),
      Paint()..color = AppColors.acaoBarro,
    );

    // Duas páginas do livro: esquerda mais clara, direita em pêssego.
    final left = Path()
      ..moveTo(s * 0.26, s * 0.30)
      ..lineTo(s * 0.47, s * 0.34)
      ..lineTo(s * 0.47, s * 0.74)
      ..quadraticBezierTo(s * 0.37, s * 0.66, s * 0.26, s * 0.66)
      ..close();
    final right = Path()
      ..moveTo(s * 0.74, s * 0.30)
      ..lineTo(s * 0.53, s * 0.34)
      ..lineTo(s * 0.53, s * 0.74)
      ..quadraticBezierTo(s * 0.63, s * 0.66, s * 0.74, s * 0.66)
      ..close();
    canvas.drawPath(left, Paint()..color = AppColors.textoInverso);
    canvas.drawPath(right, Paint()..color = AppColors.fundoPessego);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
