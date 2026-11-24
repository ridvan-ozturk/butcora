import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// BUTCORA logosu: zümrüt zemin üzerinde altın renkli "B".
/// Uygulama ikonu ve splash görselleri de bu widget'tan üretilir
/// (tool/generate_logo_test.dart).
class ButcoraLogo extends StatelessWidget {
  const ButcoraLogo({
    super.key,
    this.size = 96,
    this.background = true,
    this.cornerRadiusRatio = 0.28,
    this.letterScale = 0.62,
  });

  final double size;

  /// false ise yalnızca "B" çizilir (adaptive ikon ön planı, splash).
  final bool background;

  /// Köşe yuvarlaklığı / boyut. 0 = kare.
  final double cornerRadiusRatio;

  /// Harf yüksekliği / boyut.
  final double letterScale;

  static const gold = AppColors.accent;
  static const goldLight = Color(0xFFFCD34D);
  static const emerald = AppColors.primary;
  static const emeraldDark = Color(0xFF115E59);

  @override
  Widget build(BuildContext context) {
    final letter = ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [goldLight, gold],
      ).createShader(bounds),
      child: Text(
        'B',
        style: TextStyle(
          fontFamily: AppConstants.fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: size * letterScale,
          height: 1,
          color: Colors.white,
        ),
      ),
    );

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: background
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(size * cornerRadiusRatio),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [emerald, emeraldDark],
                ),
              )
            : const BoxDecoration(),
        // Poppins'in yazı kutusu harfin altında boşluk bırakıyor; "B"yi
        // görsel olarak ortalamak için harf boyunun %11,8'i kadar aşağı
        // kaydır (üretilen PNG'de ölçülerek ayarlandı).
        child: Center(
          child: Transform.translate(
            offset: Offset(0, size * letterScale * 0.118),
            child: letter,
          ),
        ),
      ),
    );
  }
}
