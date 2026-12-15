import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// AppTheme — sumber kebenaran tunggal untuk semua token visual di app.
///
/// SOURCE OF TRUTH (prioritas):
/// 1) docs/design_sasacation/sasacation_design_system_v1.1_production_spec.md
/// 2) docs/design_sasacation/sasacation_design_system_v1.1/DESIGN.md
/// 3) docs/design_sasacation/sasacation/DESIGN.md (referensi brand/historis)
///
/// Catatan kompatibilitas:
/// - Nama token lama dipertahankan sebagai alias agar kode existing tidak pecah.
/// - Nilai token mengikuti v1.1 Production Spec saat ada konflik.
class AppTheme {
  // ─── Warna inti (alias kompatibilitas) ────────────────────────────────────
  static const Color primaryColor = Color(0xFF008080); // primary-container
  static const Color secondaryColor = Color(0xFFFE6A34); // CTA/secondary-container (v1.1)
  static const Color accentColor = Color(0xFFAB3500); // accent harga/promo (v1.1)

  // ─── Skema warna M3 (v1.1) ────────────────────────────────────────────────
  static const Color surface = Color(0xFFFCF9F8);
  static const Color surfaceDim = Color(0xFFDBDAD9);
  static const Color surfaceBright = Color(0xFFFBF9F8);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3F3);
  static const Color surfaceContainer = Color(0xFFF0EDED);
  static const Color surfaceContainerHigh = Color(0xFFE9E8E7);
  static const Color surfaceContainerHighest = Color(0xFFE3E2E2);
  static const Color onSurface = Color(0xFF1B1C1C);
  static const Color onSurfaceVariant = Color(0xFF3E4949);
  static const Color inverseSurface = Color(0xFF303030);
  static const Color inverseOnSurface = Color(0xFFF2F0F0);
  static const Color outline = Color(0xFF6E7979);
  static const Color outlineVariant = Color(0xFFBEC9C8);
  static const Color surfaceTint = Color(0xFF0B6969);

  static const Color primary = Color(0xFF006565);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF008080);
  static const Color onPrimaryContainer = Color(0xFF92DFDF);
  static const Color primaryTint = Color(0xFFE3FFFE); // latar badge/tile info
  static const Color inversePrimary = Color(0xFF87D4D3);

  static const Color secondary = Color(0xFFAB3500);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFE6A34);
  static const Color onSecondaryContainer = Color(0xFF5D1900);

  static const Color tertiary = Color(0xFF7C2400);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFA43300);
  static const Color onTertiaryContainer = Color(0xFFFFC5B2);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ─── Semantic / status (v1.1 + audit) ─────────────────────────────────────
  static const Color cta = secondaryContainer; // #FE6A34
  static const Color onCta = onSurface; // #1B1C1C (WAJIB, kontras AA)
  static const Color ctaDeep = onSecondaryContainer; // #5D1900

  static const Color success = Color(0xFF16A34A);
  static const Color successText = Color(0xFF15803D);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF06B6D4);
  static const Color infoContainer = Color(0xFFCFFAFE);

  // Alias kompatibilitas lama
  static const Color successColor = success;
  static const Color loveColor = Color(0xFFEA4335); // wishlist aktif
  static const Color ratingColor = Color(0xFFFFC107); // bintang rating

  // Teks tersier (v1.1) — untuk satuan harga/timestamp/keterangan
  static const Color textTertiary = Color(0xFF5A6565);

  static const Color backgroundColor = surface;
  static const Color surfaceColor = surfaceContainerLowest;

  // ─── Radius ──────────────────────────────────────────────────────────────
  // Token skala v1.1 (nilai eksplisit) — gunakan ini untuk komponen baru.
  static const double radius4 = 4; // badge mikro / baris tipis
  static const double radius8 = 8; // input kecil, tooltip
  static const double radius12 = 12; // tile ListRow, thumbnail kecil
  static const double radius16 = 16; // tombol CTA, kartu sekunder/daftar
  static const double radius24 = 24; // kartu besar, bottom sheet
  static const double radiusPill = 9999;

  // Alias kompatibilitas kode lama (JANGAN ubah nilai tanpa migrasi).
  static const double radiusSm = radius4;
  static const double radiusDefault = radius8;
  static const double radiusMd = radius12;
  static const double radiusInput = radius12;
  static const double radiusLg = radius16;
  static const double radiusXl = radius24;
  static const double radiusFull = radiusPill;
  static const double radiusButton = radius16; // Button v1.1
  static const double radiusCard = 20; // legacy card radius (tetap)
  static const double radiusCardOuter = radius24; // Card luar v1.1
  static const double radiusCardInner = radius16; // Card dalam v1.1
  static const double radiusSheet = radius24; // BottomSheet v1.1

  // ─── Spacing (v1.1) ───────────────────────────────────────────────────────
  static const double spacingBaseline = 4;
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingGutter = 20; // gutter halaman mobile v1.1
  static const double spacingMarginMobile = 20;
  static const double spacingSectionGap = 28;
  static const double spacingXl = 24;
  static const double spacingXxl = 32;
  static const double minTouchTarget = 44;

  // ─── Shadow / elevation (v1.1) ────────────────────────────────────────────
  static List<BoxShadow> get elevationSm => const [
        BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
      ];
  static List<BoxShadow> get elevationMd => const [
        BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4)),
      ];
  static List<BoxShadow> get elevationLg => const [
        BoxShadow(color: Color(0x1A000000), blurRadius: 15, offset: Offset(0, 10)),
      ];
  static List<BoxShadow> get elevationXl => const [
        BoxShadow(color: Color(0x1A000000), blurRadius: 25, offset: Offset(0, 20)),
      ];

  // Alias lama
  static List<BoxShadow> get softCardShadow => elevationSm;
  static List<BoxShadow> get floatingShadow => elevationLg;

  // Gradient bottom-up untuk overlay teks di atas gambar (Product Cards)
  static const LinearGradient imageOverlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Colors.transparent, Color(0xA6000000)],
    stops: [0.0, 0.4, 1.0],
  );
 
  static ThemeData light() {
    final textTheme = _buildTextTheme();
 
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        surfaceContainerLowest: surfaceContainerLowest,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
        outline: outline,
        outlineVariant: outlineVariant,
        inverseSurface: inverseSurface,
        onInverseSurface: inverseOnSurface,
        inversePrimary: inversePrimary,
        surfaceTint: surfaceTint,
      ),
      scaffoldBackgroundColor: backgroundColor,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 64,
        backgroundColor: surface.withValues(alpha: 0.8),
        foregroundColor: onSurface,
        titleTextStyle: textTheme.headlineMedium?.copyWith(color: onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
        color: surfaceContainerLowest,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: const BorderSide(color: primaryContainer, width: 1.5),
        ),
        hintStyle: TextStyle(color: textTertiary, fontFamily: GoogleFonts.plusJakartaSans().fontFamily),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: const Size(minTouchTarget, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusButton),
          ),
        ),
      ),
      // Tombol CTA hero (orange) tidak punya ThemeData bawaan Flutter —
      // dipakai lewat AppTheme.heroButtonStyle di widget yang butuh.
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceContainerLowest,
        selectedItemColor: primary,
        unselectedItemColor: outline,
        selectedLabelStyle: textTheme.labelSmall,
        unselectedLabelStyle: textTheme.labelSmall,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  // Style tombol hero CTA orange — WAJIB teks gelap on-surface (#1B1C1C)
  // sesuai Production Spec v1.1 (kontras 5.96:1). Teks putih GAGAL WCAG AA.
  static ButtonStyle heroButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: cta,
    foregroundColor: onCta,
    elevation: 0,
    minimumSize: const Size(minTouchTarget, 56),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: onCta),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusButton)),
  );
 
  static TextTheme _buildTextTheme() {
    final base = GoogleFonts.plusJakartaSansTextTheme();
    return base.copyWith(
      // display-lg: 32/40, 700
      displayLarge: base.displayLarge?.copyWith(
          fontSize: 32, fontWeight: FontWeight.w700, height: 40 / 32, color: onSurface),
      // headline-lg: 28/36, 700
      headlineLarge: base.headlineLarge?.copyWith(
          fontSize: 28, fontWeight: FontWeight.w700, height: 36 / 28, color: onSurface),
      // headline-md: 24/32, 700 (juga dipakai untuk headline-lg-mobile, sama persis nilainya)
      headlineMedium: base.headlineMedium?.copyWith(
          fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24, color: onSurface),
      // title-lg: 18/24, 600
      titleLarge: base.titleLarge?.copyWith(
          fontSize: 18, fontWeight: FontWeight.w600, height: 24 / 18, color: onSurface),
      // body-lg: 16/24, 400
      bodyLarge: base.bodyLarge?.copyWith(
          fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16, color: onSurface),
      // body-md: 14/20, 400
      bodyMedium: base.bodyMedium?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14, color: onSurfaceVariant),
      // body-sm: 14/20, 400
      bodySmall: base.bodySmall?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w400, height: 20 / 14, color: onSurfaceVariant),
      // label-sm: 12/16, 600, letterSpacing 0.05em (~0.6px @ 12px)
      labelSmall: base.labelSmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 16 / 12,
          letterSpacing: 0.6,
          color: onSurfaceVariant),
      labelLarge: base.labelLarge?.copyWith(
          fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
    );
  }
}
 