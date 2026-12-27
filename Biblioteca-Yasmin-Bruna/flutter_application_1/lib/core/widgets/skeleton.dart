// =============================================================================
// skeleton.dart — o "esqueleto" que aparece enquanto a página carrega
// =============================================================================
// Em vez de uma rodinha a girar, mostramos manchas com a forma do conteúdo que
// vai aparecer (título, cartões, fotografias...). A pessoa percebe logo o que
// vem aí e a página não "salta" quando os dados chegam.
//
// Como se usa:
//   Skeleton(
//     child: Column(children: [SkeletonBox(height: 20, width: 120), ...]),
//   )
// O `Skeleton` faz todas as manchas lá dentro pulsarem ao mesmo tempo.
// =============================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Faz o conteúdo pulsar (mais claro, mais escuro, mais claro...) em ciclo.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child});

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

// `SingleTickerProviderStateMixin` dá ao `AnimationController` o "relógio"
// de que precisa para avançar a animação a cada imagem do ecrã.
class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true); // vai e volta, sem parar

  @override
  void dispose() {
    // Parar o relógio ao sair da página; senão gastava bateria à toa.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Leitores de ecrã dizem "A carregar" em vez de lerem manchas vazias.
    return Semantics(
      label: 'A carregar',
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          // A opacidade oscila entre 45 % e 100 %.
          opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Uma mancha (retângulo arredondado) do esqueleto.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = 8,
    this.circle = false,
  });

  /// `null` = ocupa a largura toda que tiver disponível.
  final double? width;
  final double height;
  final double radius;

  /// Verdadeiro para fotografias redondas (autores, avatares).
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.fundoAreia,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Um cartão vazio com a moldura dos cartões da app, para pôr manchas dentro.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.fundoSuperficie,
        border: Border.all(color: AppColors.bordaSuave),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
