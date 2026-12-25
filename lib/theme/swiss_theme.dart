import 'dart:ui' show PointMode;
import 'package:flutter/material.dart';
import 'swiss_motion.dart';

/// ============================================================================
/// SWISS EDITORIAL DESIGN SYSTEM FOR CAMPUSTRADE UPI YPTK PADANG
/// ============================================================================
/// Design Decisions (R-31):
/// - Palette: High-contrast paper canvas (#FFFFFF / #F7F7F9) with #222222 primary ink,
///   #5B6472 muted ink (5.98:1 AA), #C81E3A crimson CTA (5.67:1 AA), #047857 emerald
///   verification status (5.48:1 AA), and #4338CA indigo escrow accent (7.90:1 AA).
/// - Typography: Display uses tabular figures so prices and checkout totals align
///   vertically; monospace is reserved strictly for NIM, order codes, and coordinates.
/// - Radius & Borders: 16px structural cards, 10-12px interactive controls, 6px status
///   tags, with 3:1 control outlines and visible keyboard focus indicators.
class SwissColors {
  // --- PUBLIC MARKETPLACE & CHECKOUT TOKENS (WCAG AA VERIFIED) ---
  static const Color canvasPure = Color(0xFFFFFFFF);
  static const Color canvasWarm = Color(0xFFF7F7F9);
  static const Color inkPrimary = Color(0xFF222222);
  static const Color inkSecondary = Color(0xFF52525B); // 7.93:1 on white
  static const Color inkMuted = Color(0xFF5B6472); // 5.98:1 on white, 5.59:1 on warm
  static const Color borderHairline = Color(0xFFE2E8F0);
  static const Color controlBorder = Color(0xFF8B95A5); // >= 3.0:1 non-text contrast

  // Semantic Accents (All >= 5.0:1 against white text and white surfaces)
  static const Color rauschCoral = Color(0xFFC81E3A); // 5.67:1 primary transaction CTA
  static const Color verifiedEmerald = Color(0xFF047857); // 5.48:1 QC & KTM verified
  static const Color cautionAmber = Color(0xFFB45309); // 5.02:1 pending verification
  static const Color dangerRose = Color(0xFFBE123C); // 6.30:1 destructive / rejected

  // --- GEOSPATIAL RADAR & COD LOGISTICS ---
  static const Color uberBlack = Color(0xFF09090B);
  static const Color uberGrayInactive = Color(0xFFF1F5F9);
  static const Color uberBorder = Color(0xFFCBD5E1);

  // --- ESCROW & ADMIN CMS CONSOLE TOKENS ---
  static const Color escrowIndigo = Color(0xFF4338CA); // 7.90:1 escrow accent
  static const Color escrowBg = Color(0xFFF8FAFC);
  static const Color escrowBorder = Color(0xFFCBD5E1);

  static const Color adminVoid = Color(0xFF0A0E1A);
  static const Color adminPanel = Color(0xFF111827);
  static const Color adminElevated = Color(0xFF1E293B);
  static const Color adminHairline = Color(0xFF334155);
  static const Color adminControlBorder = Color(0xFF64748B); // >= 3.1:1 on #111827 & #1E293B
  static const Color adminTextHigh = Color(0xFFF8FAFC); // 16.96:1 on #111827
  static const Color adminTextLow = Color(0xFF94A3B8); // 5.71:1 on #1E293B
  static const Color adminTextIndigo = Color(0xFFA5B4FC); // 7.34:1 on #1E293B
  static const Color adminTextEmerald = Color(0xFF34D399); // 7.61:1 on #1E293B
  static const Color adminTextAmber = Color(0xFFFBBF24); // 8.76:1 on #1E293B
  static const Color adminTextRose = Color(0xFFFB7185); // 6.02:1 on #111827, 5.01:1 on #1E293B
  static const Color adminPrimaryBtn = Color(0xFF4F46E5); // 6.29:1 with #FFFFFF
  static const Color linearLavender = Color(0xFF6366F1);
  static const Color adminAccentCyan = Color(0xFF38BDF8); // 8.20:1 on #1E293B
  static const Color adminAccentEmerald = Color(0xFF34D399);
  static const Color adminAccentAmber = Color(0xFFFBBF24);

  // Compatibility Tokens
  static const Color surface = Color(0xFFFAFAFA);
  static const Color obsidian = Color(0xFF09090B);
  static const Color white = Color(0xFFFFFFFF);

  // Zinc Scale
  static const Color zinc50 = Color(0xFFFAFAFA);
  static const Color zinc100 = Color(0xFFF4F4F5);
  static const Color zinc200 = Color(0xFFE4E4E7);
  static const Color zinc300 = Color(0xFFD4D4D8);
  static const Color zinc400 = Color(0xFFA1A1AA);
  static const Color zinc500 = Color(0xFF71717A);
  static const Color zinc600 = Color(0xFF52525B);
  static const Color zinc700 = Color(0xFF3F3F46);
  static const Color zinc800 = Color(0xFF27272A);
  static const Color zinc900 = Color(0xFF18181B);
  static const Color zinc950 = Color(0xFF09090B);

  // Indigo Scale
  static const Color indigo50 = Color(0xFFEEF2FF);
  static const Color indigo100 = Color(0xFFE0E7FF);
  static const Color indigo200 = Color(0xFFC7D2FE);
  static const Color indigo400 = Color(0xFF818CF8);
  static const Color indigo500 = Color(0xFF6366F1);
  static const Color indigo600 = Color(0xFF4F46E5);
  static const Color indigo700 = Color(0xFF4338CA);
  static const Color indigo800 = Color(0xFF3730A3);
  static const Color indigo950 = Color(0xFF1E1B4B);

  // Emerald Scale
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald200 = Color(0xFFA7F3D0);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald500 = Color(0xFF10B981);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald800 = Color(0xFF065F46);
  static const Color emerald900 = Color(0xFF064E3B);
  static const Color emerald950 = Color(0xFF022C22);

  // Amber Scale
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber200 = Color(0xFFFDE68A);
  static const Color amber300 = Color(0xFFFCD34D);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color amber600 = Color(0xFFD97706);
  static const Color amber700 = Color(0xFFB45309);
  static const Color amber800 = Color(0xFF92400E);
  static const Color amber900 = Color(0xFF78350F);
  static const Color amber950 = Color(0xFF451A03);

  // Rose Scale
  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose100 = Color(0xFFFFE4E6);
  static const Color rose200 = Color(0xFFFECDD3);
  static const Color rose400 = Color(0xFFFB7185);
  static const Color rose500 = Color(0xFFF43F5E);
  static const Color rose600 = Color(0xFFE11D48);
  static const Color rose700 = Color(0xFFBE123C);

  // Blue Scale
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue800 = Color(0xFF1E40AF);

  static Color? get canvasSubtle => null;
}

class SwissTheme {
  static final WidgetStateProperty<MouseCursor> _accessibleCursor =
      WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) {
      return SystemMouseCursors.forbidden;
    }
    return SystemMouseCursors.click;
  });

  static const PageTransitionsTheme _pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: SwissPageTransitionsBuilder(),
      TargetPlatform.iOS: SwissPageTransitionsBuilder(),
      TargetPlatform.windows: SwissPageTransitionsBuilder(),
      TargetPlatform.macOS: SwissPageTransitionsBuilder(),
      TargetPlatform.linux: SwissPageTransitionsBuilder(),
      TargetPlatform.fuchsia: SwissPageTransitionsBuilder(),
    },
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: _pageTransitionsTheme,
      scaffoldBackgroundColor: SwissColors.canvasPure,
      focusColor: SwissColors.rauschCoral.withValues(alpha: 0.16),
      hoverColor: SwissColors.inkPrimary.withValues(alpha: 0.04),
      colorScheme: const ColorScheme.light(
        primary: SwissColors.rauschCoral,
        onPrimary: SwissColors.white,
        secondary: SwissColors.escrowIndigo,
        onSecondary: SwissColors.white,
        surface: SwissColors.canvasPure,
        onSurface: SwissColors.inkPrimary,
        error: SwissColors.dangerRose,
        onError: SwissColors.white,
      ),
      dividerColor: SwissColors.borderHairline,
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SwissColors.zinc200;
            }
            if (states.contains(WidgetState.pressed)) {
              return const Color(0xFF9F1239);
            }
            if (states.contains(WidgetState.hovered)) {
              return const Color(0xFFB01833);
            }
            return SwissColors.rauschCoral;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SwissColors.zinc600;
            }
            return SwissColors.white;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(color: SwissColors.inkPrimary, width: 2);
            }
            return BorderSide.none;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SwissColors.zinc500;
            }
            return SwissColors.inkPrimary;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return SwissColors.zinc200;
            }
            if (states.contains(WidgetState.hovered)) {
              return SwissColors.zinc100;
            }
            return SwissColors.canvasPure;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(color: SwissColors.rauschCoral, width: 2);
            }
            if (states.contains(WidgetState.disabled)) {
              return const BorderSide(color: SwissColors.zinc300);
            }
            return const BorderSide(color: SwissColors.controlBorder);
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwissColors.canvasPure,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.rauschCoral, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.dangerRose, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: SwissColors.canvasPure,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: SwissColors.borderHairline),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SwissColors.inkPrimary,
        contentTextStyle: const TextStyle(
          color: SwissColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ThemeData get darkAdminTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      pageTransitionsTheme: _pageTransitionsTheme,
      scaffoldBackgroundColor: SwissColors.adminVoid,
      colorScheme: const ColorScheme.dark(
        primary: SwissColors.adminPrimaryBtn,
        onPrimary: SwissColors.white,
        secondary: SwissColors.adminTextIndigo,
        onSecondary: SwissColors.adminVoid,
        surface: SwissColors.adminPanel,
        onSurface: SwissColors.adminTextHigh,
        error: SwissColors.dangerRose,
        onError: SwissColors.white,
      ),
      dividerColor: SwissColors.adminHairline,
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SwissColors.adminElevated;
            }
            if (states.contains(WidgetState.pressed)) {
              return SwissColors.indigo800;
            }
            if (states.contains(WidgetState.hovered)) {
              return SwissColors.indigo700;
            }
            return SwissColors.adminPrimaryBtn;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SwissColors.adminTextLow;
            }
            return SwissColors.white;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(color: SwissColors.adminTextHigh, width: 2);
            }
            return BorderSide.none;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
          foregroundColor: const WidgetStatePropertyAll(SwissColors.adminTextHigh),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return const Color(0xFF273549);
            }
            return SwissColors.adminElevated;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(color: SwissColors.adminTextIndigo, width: 2);
            }
            return const BorderSide(color: SwissColors.adminControlBorder);
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          mouseCursor: _accessibleCursor,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SwissColors.adminElevated,
        labelStyle: mono(size: 10.5, color: SwissColors.adminTextLow),
        hintStyle: sans(size: 12, color: SwissColors.adminTextLow),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.adminControlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.adminControlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: SwissColors.adminTextIndigo, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: SwissColors.adminPanel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: SwissColors.adminHairline),
        ),
      ),
    );
  }

  static TextStyle display({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    Color color = SwissColors.inkPrimary,
    double? height,
    double letterSpacing = -0.3,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle sans({
    double size = 12,
    FontWeight weight = FontWeight.w500,
    Color color = SwissColors.inkSecondary,
    double? height,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      decoration: decoration,
    );
  }

  static TextStyle mono({
    double size = 10,
    FontWeight weight = FontWeight.w600,
    Color color = SwissColors.inkSecondary,
    double letterSpacing = 0.3,
    TextDecoration? decoration,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      decoration: decoration,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Format Rupiah dengan Tabular Figures (contoh: Rp 180.000)
  static String formatRupiah(int amount, {bool withPrefix = true}) {
    final bool isNegative = amount < 0;
    final String digits = amount.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    final String formatted = buffer.toString();
    final String sign = isNegative ? '-' : '';
    return withPrefix ? '${sign}Rp $formatted' : '$sign$formatted';
  }
}

/// ============================================================================
/// ZERO-OVERFLOW RESPONSIVE PRIMITIVES
/// ============================================================================

class SwissResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int crossAxisCount;
  final double spacing;
  final double runSpacing;

  const SwissResponsiveGrid({
    super.key,
    required this.children,
    required this.crossAxisCount,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final List<Widget> rows = [];
    final int safeCols = crossAxisCount.clamp(1, 12);

    for (int i = 0; i < children.length; i += safeCols) {
      if (safeCols == 1) {
        rows.add(children[i]);
      } else {
        final int end = (i + safeCols < children.length) ? i + safeCols : children.length;
        final List<Widget> rowChildren = [];

        for (int j = i; j < end; j++) {
          rowChildren.add(Expanded(child: children[j]));
          if (j < end - 1) {
            rowChildren.add(SizedBox(width: spacing));
          }
        }

        final int remaining = safeCols - (end - i);
        for (int k = 0; k < remaining; k++) {
          rowChildren.add(SizedBox(width: spacing));
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }

        // Setiap baris disamakan tingginya agar kartu bersebelahan simetris.
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowChildren,
            ),
          ),
        );
      }

      if (i + safeCols < children.length) {
        rows.add(SizedBox(height: runSpacing));
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Baris dua kolom (atau lebih) dengan lebar dan tinggi seragam.
/// Anak tidak boleh berisi LayoutBuilder karena memakai IntrinsicHeight.
class SwissEqualHeightRow extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const SwissEqualHeightRow({
    super.key,
    required this.children,
    this.spacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> items = [];
    for (int i = 0; i < children.length; i++) {
      items.add(Expanded(child: children[i]));
      if (i < children.length - 1) items.add(SizedBox(width: spacing));
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items,
      ),
    );
  }
}

class SwissSplitHeader extends StatelessWidget {
  final Widget title;
  final Widget? trailing;
  final double spacing;
  final double runSpacing;
  final WrapAlignment alignment;
  final WrapCrossAlignment crossAxisAlignment;

  const SwissSplitHeader({
    super.key,
    required this.title,
    this.trailing,
    this.spacing = 12.0,
    this.runSpacing = 10.0,
    this.alignment = WrapAlignment.spaceBetween,
    this.crossAxisAlignment = WrapCrossAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: crossAxisAlignment,
      spacing: spacing,
      runSpacing: runSpacing,
      children: [
        title,
        if (trailing != null) trailing!,
      ],
    );
  }
}

class SwissFormRow extends StatelessWidget {
  final Widget first;
  final Widget second;
  final double spacing;
  final double breakpoint;

  const SwissFormRow({
    super.key,
    required this.first,
    required this.second,
    this.spacing = 12.0,
    this.breakpoint = 620.0,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    if (screenWidth / textScale >= breakpoint) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          SizedBox(width: spacing),
          Expanded(child: second),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        first,
        SizedBox(height: spacing),
        second,
      ],
    );
  }
}

/// Baris tombol aksi dengan lebar dan tinggi yang sama persis.
/// Otomatis bertumpuk penuh lebar pada layar sempit atau perbesaran teks tinggi.
class SwissSymmetricActions extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double minItemWidth;

  const SwissSymmetricActions({
    super.key,
    required this.children,
    this.spacing = 10.0,
    this.minItemWidth = 210.0,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    if (children.length == 1) {
      return SizedBox(width: double.infinity, child: children.first);
    }

    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double effectiveWidth = (screenWidth - 72) / textScale;
    final bool asRow = effectiveWidth / children.length >= minItemWidth;

    final List<Widget> items = [];
    for (int i = 0; i < children.length; i++) {
      items.add(asRow ? Expanded(child: children[i]) : children[i]);
      if (i < children.length - 1) {
        items.add(
          asRow ? SizedBox(width: spacing) : SizedBox(height: spacing),
        );
      }
    }

    if (asRow) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: items,
    );
  }
}

class SwissMarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final double speed;
  final double blankSpace;

  const SwissMarqueeText({
    super.key,
    required this.text,
    required this.style,
    this.speed = 38.0,
    this.blankSpace = 60.0,
  });

  @override
  State<SwissMarqueeText> createState() => _SwissMarqueeTextState();
}

class _SwissMarqueeTextState extends State<SwissMarqueeText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _textWidth = 0.0;
  double _totalLoopWidth = 0.0;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  void _calculateMetrics(bool disableAnimations) {
    if (disableAnimations || _isPaused) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      return;
    }

    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    _textWidth = textPainter.width;
    _totalLoopWidth = _textWidth + widget.blankSpace;

    if (_totalLoopWidth > 0 && widget.speed > 0) {
      final int durationMs =
          ((_totalLoopWidth / widget.speed) * 1000).toInt().clamp(1000, 120000);
      final newDuration = Duration(milliseconds: durationMs);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isPaused) return;
        if (_controller.duration != newDuration) {
          _controller.duration = newDuration;
        }
        if (!_controller.isAnimating) {
          _controller.repeat();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      return Text(
        widget.text,
        style: widget.style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _calculateMetrics(reduceMotion);

        return Row(
          children: [
            Expanded(
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.centerLeft,
                  minWidth: 0.0,
                  maxWidth: double.infinity,
                  minHeight: 0.0,
                  maxHeight: double.infinity,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final double offset = -(_controller.value * _totalLoopWidth);
                      return Transform.translate(
                        offset: Offset(offset, 0),
                        child: child,
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.text, style: widget.style, maxLines: 1),
                        SizedBox(width: widget.blankSpace),
                        Text(widget.text, style: widget.style, maxLines: 1),
                        SizedBox(width: widget.blankSpace),
                        Text(widget.text, style: widget.style, maxLines: 1),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: _isPaused ? 'Jalankan teks pengumuman' : 'Jeda teks pengumuman',
              icon: Icon(
                _isPaused ? Icons.play_arrow : Icons.pause,
                size: 16,
                color: widget.style.color ?? SwissColors.inkPrimary,
              ),
              onPressed: () {
                setState(() {
                  _isPaused = !_isPaused;
                  if (_isPaused) {
                    _controller.stop();
                  } else {
                    _controller.repeat();
                  }
                });
              },
            ),
          ],
        );
      },
    );
  }
}

class SwissGridBackground extends StatelessWidget {
  final Widget child;
  const SwissGridBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SwissDotGridPainter(),
      child: child,
    );
  }
}

class _SwissDotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint bgPaint = Paint()..color = SwissColors.canvasWarm;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final Paint dotPaint = Paint()
      ..color = SwissColors.borderHairline
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    const double spacing = 24.0;
    final List<Offset> points = [];
    for (double x = 12; x < size.width; x += spacing) {
      for (double y = 12; y < size.height; y += spacing) {
        points.add(Offset(x, y));
      }
    }
    canvas.drawPoints(PointMode.points, points, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
