import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/theme_color.dart';

// The app's look in one place: the design values below, and [buildTheme], which applies
// them to every Material component. Restyle here rather than in individual widgets.

// region shapes

// Corner radii follow the card's role: the big status card is the hero and gets the
// extra-large shape; the smaller cards around it share one radius so they read as a group.

/// Status card.
const kHeroRadius = 28.0;

/// Traffic, usage and banner cards.
const kCardRadius = 20.0;

/// Material's default card radius, for the other cards in the app.
const kSmallCardRadius = 12.0;

/// Dialogs (Material's default radius).
const kDialogRadius = 28.0;

/// Menus and dropdown lists.
const kMenuRadius = 16.0;

/// Text fields and dropdown fields, like the small cards they sit in.
const kInputRadius = 12.0;

/// Superellipse ("squircle") corners everywhere: they blend into the edges more smoothly
/// than circular ones.
RoundedSuperellipseBorder roundedShape(
  double radius, {
  BorderSide side = BorderSide.none,
}) => RoundedSuperellipseBorder(
  borderRadius: BorderRadius.circular(radius),
  side: side,
);

// endregion

// region form spacing

/// Space between stacked fields in a form card (fragments, noises).
const kFieldGap = 16.0;

/// Space on each side of the "–" between a min and a max field.
const kRangeDashGap = 12.0;

// endregion

// region brand palette (AGHVPN, from the approved UI reference)

/// Near-black primary background.
const kBrandBackground = Color(0xFF05090B);

/// Dark-charcoal secondary background (cards sit on it).
const kBrandSurface = Color(0xFF0B1316);

/// Raised card surface.
const kBrandSurfaceHigh = Color(0xFF111C20);

/// Neon teal: primary accent (buttons, active states).
const kBrandTeal = Color(0xFF00F0B2);

/// Cyan: secondary accent.
const kBrandCyan = Color(0xFF22D3EE);

/// Emerald: supporting accent (success, connected).
const kBrandEmerald = Color(0xFF34D399);

/// White main text.
const kBrandText = Color(0xFFF4FAF8);

/// Cool gray secondary text.
const kBrandTextMuted = Color(0xFF8DA2A8);

/// Subtle card border.
const kBrandBorder = Color(0xFF1C2D32);

/// Error red (kept soft so it doesn't fight the teal accent).
const kBrandError = Color(0xFFFF6B6B);

// endregion

/// The dark brand scheme used for the whole app.
ColorScheme _brandScheme() => const ColorScheme(
  brightness: Brightness.dark,
  primary: kBrandTeal,
  onPrimary: Color(0xFF03130F),
  primaryContainer: Color(0xFF0C3B33),
  onPrimaryContainer: Color(0xFFBFFBEA),
  secondary: kBrandCyan,
  onSecondary: Color(0xFF031417),
  secondaryContainer: Color(0xFF0E3840),
  onSecondaryContainer: Color(0xFFCDF6FF),
  tertiary: kBrandEmerald,
  onTertiary: Color(0xFF052015),
  tertiaryContainer: Color(0xFF123B2B),
  onTertiaryContainer: Color(0xFFCFF8E4),
  error: kBrandError,
  onError: Color(0xFF2A0606),
  errorContainer: Color(0xFF4A1414),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: kBrandSurface,
  onSurface: kBrandText,
  surfaceDim: kBrandBackground,
  surfaceBright: Color(0xFF16242A),
  surfaceContainerLowest: kBrandBackground,
  surfaceContainerLow: Color(0xFF0A1215),
  surfaceContainer: kBrandSurface,
  surfaceContainerHigh: kBrandSurfaceHigh,
  surfaceContainerHighest: Color(0xFF172A30),
  onSurfaceVariant: kBrandTextMuted,
  outline: Color(0xFF2E4348),
  outlineVariant: kBrandBorder,
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: kBrandText,
  onInverseSurface: kBrandBackground,
  inversePrimary: Color(0xFF007A5C),
);

/// The app theme. The brand dark scheme is used for both modes (the UI is dark by design);
/// [brightness] light still gets the seeded palette from [color] for users who pick it.
/// [language] picks the font: Vira for Persian, Fira Code for English.
ThemeData buildTheme(
  Brightness brightness,
  ThemeColor color, {
  AppLanguage language = AppLanguage.fa,
}) {
  final scheme = brightness == Brightness.dark
      ? _brandScheme()
      : ColorScheme.fromSeed(seedColor: color.seed, brightness: brightness);
  return _buildTheme(scheme, language.fontFamily);
}

/// Scales the theme's [TextTheme] styles by 1.1× without touching
/// explicit `monospace` styles or overriding system accessibility text scaling.
ThemeData scaleThemeText(ThemeData theme) => theme.copyWith(
  textTheme: theme.textTheme.apply(fontSizeFactor: 1.1),
  primaryTextTheme: theme.primaryTextTheme.apply(fontSizeFactor: 1.1),
);

ThemeData _buildTheme(ColorScheme scheme, String fontFamily) {
  final inputDecoration = InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(kInputRadius),
    ),
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: fontFamily,
    // Persian glyphs come from Vira; Latin glyphs from Fira Code (Vira includes both).
    fontFamilyFallback: const ['Vira', 'FiraCode'],
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 20),
    ),
    // Superellipse corners for every card and dialog.
    cardTheme: CardThemeData(shape: roundedShape(kSmallCardRadius)),
    dialogTheme: DialogThemeData(shape: roundedShape(kDialogRadius)),
    // One style for every text and dropdown field. For filled fields instead of outlined:
    // InputDecorationTheme(filled: true, border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: …)).
    inputDecorationTheme: inputDecoration,
    menuTheme: MenuThemeData(
      style: MenuStyle(
        shape: WidgetStatePropertyAll(roundedShape(kMenuRadius)),
      ),
    ),
    // DropdownMenu doesn't fall back to the theme's inputDecorationTheme (it'd get Flutter's
    // 4 px corners), so its field gets the same one.
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: inputDecoration,
      menuStyle: MenuStyle(
        shape: WidgetStatePropertyAll(roundedShape(kMenuRadius)),
      ),
    ),
    // Floating messages, shaped like the small cards.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: roundedShape(kSmallCardRadius),
    ),
    // Material Symbols Rounded variable axes; tweak here to restyle every icon.
    iconTheme: IconThemeData(
      color: scheme.onSurfaceVariant,
      fill: 0,
      weight: 400,
      grade: 0,
      opticalSize: 24,
    ),
  );
}
