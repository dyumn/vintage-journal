part of 'vintage_textures.dart';

/// Vintage botanical illustration with mode-aware ink treatment.
///
/// Light Parchment multiplies the sepia ink into the paper; Obsidian Dark
/// converts luminance to warm parchment ink without ever colour-inverting.
class BotanicalIllustration extends StatelessWidget {
  const BotanicalIllustration(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.opacity = 1,
    this.darkOpacity,
    this.blendColor,
    this.screenBlend = false,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double opacity;
  final double? darkOpacity;
  final Color? blendColor;
  final bool screenBlend;

  // Light-mode levels push: maps near-white PNG paper (> 245) strictly to
  // pure 255 white so multiply blending leaves no faint square halo.
  static const List<double> _lightLevelsMatrix = [
    1.040816, 0, 0, 0, 0,
    0, 1.040816, 0, 0, 0,
    0, 0, 1.040816, 0, 0,
    0, 0, 0, 1, 0,
  ];

  // Luminance-only grayscale inversion tinted warm parchment (#E4E2DD).
  static const List<double> _parchmentInkMatrix = [
    -68.172, -133.836, -25.992, 0, 228,
    -67.574, -132.662, -25.764, 0, 226,
    -66.079, -129.727, -25.194, 0, 221,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget fallback(BuildContext _, Object _, StackTrace? _) =>
        const SizedBox.shrink();
    if (dark) {
      // Screen-like warm cream engraving on matte charcoal.
      final effectiveOpacity = darkOpacity ?? 0.15 * opacity;
      return IgnorePointer(
        child: Opacity(
          opacity: effectiveOpacity,
          child: ColorFiltered(
            colorFilter: const ColorFilter.matrix(_parchmentInkMatrix),
            child: Image.asset(
              assetPath,
              width: width,
              height: height,
              fit: fit,
              color: screenBlend ? colors.inkPrimary : null,
              colorBlendMode: screenBlend ? BlendMode.screen : null,
              errorBuilder: fallback,
            ),
          ),
        ),
      );
    }
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => RadialGradient(
            center: Alignment.center,
            radius: 0.78,
            colors: [
              Colors.white,
              Colors.white.withValues(alpha: 0.92),
              Colors.transparent,
            ],
            stops: const [0.0, 0.66, 1.0],
          ).createShader(bounds),
          child: ColorFiltered(
            colorFilter: const ColorFilter.matrix(_lightLevelsMatrix),
            child: Image.asset(
              assetPath,
              width: width,
              height: height,
              fit: fit,
              color: blendColor ?? colors.bgCanvas,
              colorBlendMode: BlendMode.multiply,
              errorBuilder: fallback,
            ),
          ),
        ),
      ),
    );
  }
}
