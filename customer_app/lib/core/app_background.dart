import 'package:flutter/material.dart';
import 'brand.dart';

/// Latar bergambar untuk satu halaman: warna dasar, gambar, lalu lapisan tipis.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Warna dasar: terlihat sesaat saat gambar dimuat, atau bila gambar tidak ada.
        const ColoredBox(color: kBackgroundTint),
        Image.asset(
          kBackgroundAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
        ColoredBox(
          color: kBackgroundTint.withValues(alpha: kBackgroundOverlayOpacity),
        ),
        child,
      ],
    );
  }
}

/// Memasang [AppBackground] di setiap halaman yang dibuka lewat Navigator,
/// termasuk saat animasi pindah halaman, sehingga tidak ada halaman lama
/// yang tembus terlihat di bawah halaman baru.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  static const PageTransitionsBuilder _base = ZoomPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _base.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      AppBackground(child: child),
    );
  }
}