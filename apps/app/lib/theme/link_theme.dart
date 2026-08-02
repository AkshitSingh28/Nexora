import 'package:flutter/material.dart';

/// The single source of truth for Nexora's dark Carbon visual language.
class NexoraColors {
  const NexoraColors._();

  static const background = Color(0xFF02050A);
  static const backgroundRaised = Color(0xFF060A11);
  static const ink = Color(0xFF020306);
  static const surface = Color(0xFF0B111A);
  static const surfaceStrong = Color(0xFF111722);
  static const surfaceSoft = Color(0xFF0F172A);
  static const line = Color(0xFF1C2838);
  // Soft blue-tinted raised surface (former HomeColors.softBlue).
  static const softBlue = Color(0xFF101B30);
  static const text = Color(0xFFF6F8FB);
  static const muted = Color(0xFFA8B2C7);
  static const accent = Color(0xFF2F7BFF);
  static const accentStrong = Color(0xFF126DFF);
  static const cyan = Color(0xFF81E6FF);
  static const teal = Color(0xFF8FFFE1);
  static const gold = Color(0xFFD7B56D);
  static const success = Color(0xFF20C878);
  static const warning = Color(0xFFFFB020);
  static const danger = Color(0xFFFF5A6A);
}

class NexoraSpace {
  const NexoraSpace._();

  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 10.0;
  static const smd = 12.0;
  static const md = 14.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
  static const page = 16.0;
}

class NexoraRadius {
  const NexoraRadius._();

  static const control = 12.0;
  static const feature = 16.0;
  static const floating = 24.0;
  static const pill = 999.0;
}

/// Type ramp. Sizes pair with the weights/tracking in [NexoraTextStyles]:
/// large text tightens (negative tracking), micro caps open up (positive) —
/// that pairing is where the UI's sharpness comes from.
class NexoraType {
  const NexoraType._();

  static const micro = 10.0;
  static const caption = 11.0;
  static const small = 12.0;
  static const body = 13.0;
  static const section = 15.0;
  static const title = 18.0;
  static const display = 22.0;
  static const hero = 24.0;
  static const stat = 28.0;
}

/// Canonical text styles for the ramp. Prefer these over ad-hoc TextStyles so
/// weight, tracking and line-height stay paired with each size everywhere.
class NexoraTextStyles {
  const NexoraTextStyles._();

  static const microCaps = TextStyle(
    color: NexoraColors.muted,
    fontSize: NexoraType.micro,
    fontWeight: FontWeight.w600,
    letterSpacing: .4,
  );
  static const caption = TextStyle(
    color: NexoraColors.muted,
    fontSize: NexoraType.caption,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    color: NexoraColors.text,
    fontSize: NexoraType.body,
    height: 1.35,
  );
  static const bodyMuted = TextStyle(
    color: NexoraColors.muted,
    fontSize: NexoraType.body,
    height: 1.35,
  );
  static const label = TextStyle(
    color: NexoraColors.text,
    fontSize: NexoraType.body,
    fontWeight: FontWeight.w600,
  );
  static const section = TextStyle(
    color: NexoraColors.text,
    fontSize: NexoraType.section,
    fontWeight: FontWeight.w600,
    letterSpacing: -.1,
  );
  static const title = TextStyle(
    color: NexoraColors.text,
    fontSize: NexoraType.title,
    fontWeight: FontWeight.w700,
    letterSpacing: -.2,
    height: 1.15,
  );
  static const display = TextStyle(
    color: NexoraColors.text,
    fontSize: NexoraType.display,
    fontWeight: FontWeight.w800,
    letterSpacing: -.4,
    height: 1.1,
  );
  static const stat = TextStyle(
    color: NexoraColors.text,
    fontSize: NexoraType.stat,
    fontWeight: FontWeight.w800,
    letterSpacing: -.5,
    height: 1.05,
  );
}

class NexoraIconSize {
  const NexoraIconSize._();

  static const sm = 16.0;
  static const md = 20.0;
  static const lg = 24.0;
}

/// The three sanctioned shadow levels. Cards are flat by default; `raised`
/// is for floating surfaces (nav, sheets-in-page); `overlay` for dialogs and
/// bottom sheets. One shadow ink everywhere — never per-widget improvised.
class NexoraElevation {
  const NexoraElevation._();

  static const List<BoxShadow> flat = [];
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x52000000), blurRadius: 24, offset: Offset(0, 12)),
  ];
  static const List<BoxShadow> overlay = [
    BoxShadow(color: Color(0x7A000000), blurRadius: 40, offset: Offset(0, 18)),
  ];
}

/// Motion tokens: one duration/curve vocabulary for the whole app.
class NexoraMotion {
  const NexoraMotion._();

  /// Press acknowledgement (scale-down on touch).
  static const press = Duration(milliseconds: 90);
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 200);
  static const gentle = Duration(milliseconds: 320);

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeIn;
}

class NexoraMetrics {
  const NexoraMetrics._();

  static const minTouchTarget = 48.0;
  static const controlHeight = 42.0;
  static const topBarHeight = 48.0;
  static const bottomNavHeight = 72.0;
  static const bottomNavInset = 12.0;
}

class NexoraTheme {
  const NexoraTheme._();

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: NexoraColors.accent,
      secondary: NexoraColors.cyan,
      surface: NexoraColors.surface,
      error: NexoraColors.danger,
      onPrimary: Colors.white,
      onSecondary: NexoraColors.ink,
      onSurface: NexoraColors.text,
      onError: Colors.white,
    );
    const baseText = TextStyle(
      color: NexoraColors.text,
      fontFamily: 'Inter',
      height: 1.25,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      scaffoldBackgroundColor: NexoraColors.background,
      canvasColor: NexoraColors.background,
      colorScheme: scheme,
      splashFactory: InkSparkle.splashFactory,
      textTheme: TextTheme(
        displaySmall: baseText.copyWith(
          fontSize: NexoraType.hero,
          height: 1.05,
          fontWeight: FontWeight.w800,
          letterSpacing: -.4,
        ),
        headlineSmall: baseText.copyWith(
          fontSize: NexoraType.title,
          height: 1.15,
          fontWeight: FontWeight.w700,
          letterSpacing: -.2,
        ),
        titleMedium: baseText.copyWith(
          fontSize: NexoraType.section,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseText.copyWith(fontSize: NexoraType.body),
        bodySmall: baseText.copyWith(
          color: NexoraColors.muted,
          fontSize: NexoraType.caption,
        ),
        labelLarge: baseText.copyWith(
          fontSize: NexoraType.body,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: NexoraColors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: NexoraMetrics.topBarHeight,
        titleTextStyle: TextStyle(
          color: NexoraColors.text,
          fontFamily: 'Inter',
          fontSize: NexoraType.section,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: NexoraColors.surfaceStrong,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NexoraSpace.md,
          vertical: 11,
        ),
        labelStyle: const TextStyle(color: NexoraColors.muted),
        hintStyle: const TextStyle(color: NexoraColors.muted),
        errorStyle: const TextStyle(
          color: NexoraColors.danger,
          fontSize: NexoraType.caption,
          fontWeight: FontWeight.w500,
        ),
        border: _outline(NexoraColors.line),
        enabledBorder: _outline(NexoraColors.line),
        focusedBorder: _outline(NexoraColors.accent, width: 1.4),
        errorBorder: _outline(NexoraColors.danger),
        focusedErrorBorder: _outline(NexoraColors.danger, width: 1.4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            NexoraMetrics.minTouchTarget,
            NexoraMetrics.controlHeight,
          ),
          backgroundColor: NexoraColors.accentStrong,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
            NexoraMetrics.minTouchTarget,
            NexoraMetrics.controlHeight,
          ),
          backgroundColor: NexoraColors.accentStrong,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            NexoraMetrics.minTouchTarget,
            NexoraMetrics.controlHeight,
          ),
          foregroundColor: NexoraColors.text,
          side: const BorderSide(color: NexoraColors.line),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            NexoraMetrics.minTouchTarget,
            NexoraMetrics.minTouchTarget,
          ),
          foregroundColor: NexoraColors.accent,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(NexoraMetrics.minTouchTarget),
          foregroundColor: NexoraColors.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NexoraRadius.control),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: NexoraColors.surfaceStrong,
        selectedColor: NexoraColors.accentStrong,
        disabledColor: NexoraColors.surface,
        side: const BorderSide(color: NexoraColors.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.pill),
        ),
        labelStyle: const TextStyle(
          color: NexoraColors.text,
          fontSize: NexoraType.caption,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: NexoraSpace.xs),
      ),
      cardTheme: CardThemeData(
        color: NexoraColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          side: const BorderSide(color: NexoraColors.line),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NexoraColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.floating),
          side: const BorderSide(color: NexoraColors.line),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: NexoraColors.surface,
        modalBackgroundColor: NexoraColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: NexoraColors.surfaceStrong,
        contentTextStyle: const TextStyle(
          color: NexoraColors.text,
          fontSize: NexoraType.body,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NexoraRadius.control),
          side: const BorderSide(color: NexoraColors.line),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        indicatorColor: NexoraColors.accent,
        labelColor: NexoraColors.text,
        unselectedLabelColor: NexoraColors.muted,
        labelStyle: TextStyle(fontWeight: FontWeight.w600),
        dividerColor: NexoraColors.line,
      ),
      dividerTheme: const DividerThemeData(
        color: NexoraColors.line,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static OutlineInputBorder _outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(NexoraRadius.control),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

/// Compatibility bridge while active screens migrate to [NexoraColors].
@Deprecated('Use NexoraColors')
class LinkAssets {
  static const logo = 'assets/images/nexora_logo_dark.png';
  static const logoLight = 'assets/images/nexora_logo.png';
  static const logoTransparent = 'assets/images/nexora_logo_transparent.png';
}
