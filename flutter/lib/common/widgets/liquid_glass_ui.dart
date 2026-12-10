import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:settings_ui/settings_ui.dart';

/// Design tokens for RustDesk's iOS 26/27 Liquid Glass theme.
class LiquidGlassPalette {
  LiquidGlassPalette._();

  static const Color accentLight = Color(0xFF007AFF);
  static const Color accentDark = Color(0xFF0A84FF);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color accent(BuildContext context) =>
      isDark(context) ? accentDark : accentLight;

  static Color backdropBase(BuildContext context) =>
      isDark(context) ? const Color(0xFF0B0E16) : const Color(0xFFEEF3FB);

  static Color solidCardFill(BuildContext context) =>
      isDark(context) ? const Color(0xEB1C1C1E) : const Color(0xF5FFFFFF);

  static Color inputWellFill(BuildContext context) =>
      isDark(context) ? const Color(0x2E787880) : const Color(0x14787880);

  static Color hairline(BuildContext context) =>
      isDark(context) ? const Color(0x24FFFFFF) : const Color(0x18000000);

  static Color subtleLabel(BuildContext context) =>
      isDark(context) ? const Color(0x99EBEBF5) : const Color(0x991C1C1E);

  static Color activePillBg(BuildContext context) =>
      isDark(context) ? const Color(0x330A84FF) : const Color(0x1F007AFF);

  static Color hoverPillBg(BuildContext context) =>
      isDark(context) ? const Color(0x14FFFFFF) : const Color(0x0F000000);

  static Color barSurface(BuildContext context) =>
      isDark(context) ? const Color(0x99141720) : const Color(0xB3FFFFFF);
}

/// Ambient multi-layer gradient backdrop so floating Liquid Glass chrome has
/// luminous depth and color to refract in both light and dark modes.
class LiquidGlassBackdrop extends StatelessWidget {
  const LiquidGlassBackdrop({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = LiquidGlassPalette.isDark(context);
    final background = Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF0A0D14),
                      Color(0xFF101524),
                      Color(0xFF0B0F1A),
                    ]
                  : const [
                      Color(0xFFEEF3FC),
                      Color(0xFFF6F8FD),
                      Color(0xFFE8F0FC),
                    ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.85, -0.85),
              radius: 1.25,
              colors: isDark
                  ? const [Color(0x2E1D4ED8), Color(0x001D4ED8)]
                  : const [Color(0x2860A5FA), Color(0x0060A5FA)],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.85, 0.85),
              radius: 1.25,
              colors: isDark
                  ? const [Color(0x244338CA), Color(0x004338CA)]
                  : const [Color(0x22818CF8), Color(0x00818CF8)],
            ),
          ),
        ),
      ],
    );

    if (child == null) {
      return background;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: background),
        child!,
      ],
    );
  }
}

/// Root Liquid Glass theme and adaptive quality scope for RustDesk.
class LiquidGlassAppWrapper extends StatelessWidget {
  const LiquidGlassAppWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassWidgets.wrap(
      adaptiveQuality: true,
      respectSystemAccessibility: true,
      brightnessResolver: Theme.maybeBrightnessOf,
      theme: const GlassThemeData.ios27(),
      child: child,
    );
  }
}

/// Opaque/translucent inset-grouped card surface (`GlassSurfaceStyle.solid`)
/// for scrolling content, peer cards, and settings sections.
class LiquidGlassSurfaceCard extends StatelessWidget {
  const LiquidGlassSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 22.0,
    this.width,
    this.height,
    this.color,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double? width;
  final double? height;
  final Color? color;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final isDark = LiquidGlassPalette.isDark(context);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? const Color(0x3D000000)
                : const Color(0x120F172A),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: GlassContainer.card(
        padding: padding,
        width: width,
        height: height,
        color: color ?? LiquidGlassPalette.solidCardFill(context),
        clipBehavior: clipBehavior,
        surfaceStyle: GlassSurfaceStyle.solid,
        shape: LiquidRoundedSuperellipse(borderRadius: borderRadius),
        child: child,
      ),
    );

    if (margin != null) {
      return Padding(padding: margin!, child: card);
    }
    return card;
  }
}

/// Floating refractive Liquid Glass platter for navigation sidebars, toolbars,
/// and modal dialog surfaces. Automatically propagates [GlassSurfaceStyle.solid]
/// to child controls to avoid double-refraction.
class LiquidGlassChromePlatter extends StatelessWidget {
  const LiquidGlassChromePlatter({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius = 22.0,
    this.platformViewBackdrop = false,
    this.clipBehavior = Clip.antiAlias,
    this.quality,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool platformViewBackdrop;
  final Clip clipBehavior;
  final GlassQuality? quality;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      useOwnLayer: true,
      platformViewBackdrop: platformViewBackdrop,
      shape: LiquidRoundedSuperellipse(borderRadius: borderRadius),
      clipBehavior: clipBehavior,
      quality: quality,
      padding: padding,
      margin: margin,
      width: width,
      height: height,
      child: InheritedGlassSurfaceStyle(
        surfaceStyle: GlassSurfaceStyle.solid,
        child: child,
      ),
    );
  }
}

SettingsThemeData liquidGlassSettingsLightTheme(BuildContext context) {
  return SettingsThemeData(
    settingsListBackground: Colors.transparent,
    settingsSectionBackground: const Color(0xF5FFFFFF),
    dividerColor: const Color(0x18000000),
    titleTextColor: LiquidGlassPalette.accentLight,
    leadingIconsColor: LiquidGlassPalette.accentLight,
  );
}

SettingsThemeData liquidGlassSettingsDarkTheme(BuildContext context) {
  return SettingsThemeData(
    settingsListBackground: Colors.transparent,
    settingsSectionBackground: const Color(0xEB1C1C1E),
    dividerColor: const Color(0x24FFFFFF),
    titleTextColor: LiquidGlassPalette.accentDark,
    leadingIconsColor: LiquidGlassPalette.accentDark,
  );
}
