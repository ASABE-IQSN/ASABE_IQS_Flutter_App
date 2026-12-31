import 'package:material_ui/material_ui.dart';

/// The website's colors, and a dark set built from the same navy.
@immutable
class IqsColors extends ThemeExtension<IqsColors> {
  const IqsColors({
    required this.page,
    required this.card,
    required this.heading,
    required this.text,
    required this.muted,
    required this.accent,
    required this.line,
    required this.gold,
    required this.live,
    required this.good,
    required this.placeholder,
  });

  final Color page, card, heading, text, muted, accent, line, gold, live, good, placeholder;

  static const navy = Color(0xFF002855);

  static const light = IqsColors(
    page: Color(0xFFFCF9F8),
    card: Color(0xFFFFFFFF),
    heading: navy,
    text: Color(0xFF1B1C1C),
    muted: Color(0xFF43474F),
    accent: Color(0xFF2D5AF0),
    line: Color(0xFFD9DAE0),
    gold: Color(0xFFF0AD4E),
    live: Color(0xFFBA1A1A),
    good: Color(0xFF166534),
    placeholder: Color(0xFFE5E2E1),
  );

  static const dark = IqsColors(
    page: Color(0xFF001430),
    card: Color(0xFF0B2347),
    heading: Color(0xFFFFFFFF),
    text: Color(0xFFF3F0EF),
    muted: Color(0xFFB6BFD0),
    accent: Color(0xFF8FA8FF),
    line: Color(0xFF21395F),
    gold: Color(0xFFF0AD4E),
    live: Color(0xFFFF8A80),
    good: Color(0xFF7ED6A0),
    placeholder: Color(0xFF16305A),
  );

  @override
  IqsColors copyWith() => this;

  @override
  IqsColors lerp(IqsColors? other, double t) => t < .5 || other == null ? this : other;
}

extension ThemeShortcuts on BuildContext {
  IqsColors get colors => Theme.of(this).extension<IqsColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

const cardRadius = BorderRadius.all(Radius.circular(8));

ThemeData iqsTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? IqsColors.light : IqsColors.dark;
  TextStyle serif(double size, double height) => TextStyle(
        fontFamily: 'Newsreader',
        fontWeight: FontWeight.w600,
        fontSize: size,
        height: height / size,
        color: c.heading,
      );
  TextStyle body(double size, double height, [Color? color]) =>
      TextStyle(fontFamily: 'Open Sans', fontSize: size, height: height / size, color: color ?? c.text);
  TextStyle label(double size, double height, {Color? color, double spacing = 0}) => TextStyle(
        fontFamily: 'Work Sans',
        fontWeight: FontWeight.w600,
        fontSize: size,
        height: height / size,
        letterSpacing: spacing,
        color: color ?? c.text,
      );

  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: c.page,
    extensions: [c],
    colorScheme: ColorScheme.fromSeed(seedColor: IqsColors.navy, brightness: brightness).copyWith(
      primary: c.accent,
      surface: c.page,
      onSurface: c.text,
      onSurfaceVariant: c.muted,
      outline: c.muted,
      outlineVariant: c.line,
      surfaceTint: Colors.transparent,
    ),
    textTheme: TextTheme(
      displaySmall: label(34, 40).copyWith(fontWeight: FontWeight.w700, color: c.heading),
      headlineLarge: serif(32, 38),
      headlineMedium: serif(26, 32),
      headlineSmall: serif(21, 27),
      titleMedium: label(16, 22),
      titleSmall: label(14, 20),
      bodyLarge: body(16, 24),
      bodyMedium: body(14, 20),
      bodySmall: body(13, 18, c.muted),
      labelLarge: label(14, 20),
      labelMedium: label(12, 16),
      labelSmall: label(12, 16, color: c.muted, spacing: .6),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.page,
      foregroundColor: c.heading,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: serif(24, 30),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.card, surfaceTintColor: Colors.transparent),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.accent.withValues(alpha: .16),
      height: 66,
      iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(color: s.contains(WidgetState.selected) ? c.accent : c.muted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) =>
          label(12, 16, color: s.contains(WidgetState.selected) ? c.accent : c.muted)),
    ),
    dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    chipTheme: ChipThemeData(
      backgroundColor: c.card,
      selectedColor: c.accent,
      side: BorderSide(color: c.line),
      showCheckmark: false,
      labelStyle: label(14, 20),
      secondaryLabelStyle: label(14, 20, color: brightness == Brightness.light ? Colors.white : c.page),
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      hintStyle: body(16, 24, c.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: cardRadius, borderSide: BorderSide(color: c.line)),
      enabledBorder: OutlineInputBorder(borderRadius: cardRadius, borderSide: BorderSide(color: c.line)),
      focusedBorder: OutlineInputBorder(borderRadius: cardRadius, borderSide: BorderSide(color: c.accent, width: 2)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Numbers that change in place, so digits don't jump sideways.
const steadyDigits = [FontFeature.tabularFigures()];
