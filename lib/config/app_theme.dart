import 'package:flutter/material.dart';

/// Commercial-grade, HCI-focused design system and color palette
/// for the University Equipment Inventory, Reservation, and Borrowing Management System.
/// Theme: Soft Lavender, Blush Pink, Warm Peach, and Royal Violet.
class AppTheme {
  // --- Core Brand Palette (Lavender-Blush-Peach) ---
  /// Deep Lavender: Primary accent for buttons, active nav, and AppBar gradient start
  static const Color primary = Color(0xFF7C69B8);
  static const Color primaryDark = Color(0xFF6552A2);
  static const Color primaryLight = Color(0xFF9B86D4);
  /// Soft lavender tint for pills, chip selection, and indicator highlights
  static const Color primaryTint = Color(0xFFEFEAF9);
  static const Color primaryBorder = Color(0xFFDDD6FE);

  // --- Soft Pastel Gradient Stops ---
  static const Color lavender = Color(0xFFB5A3DA);
  static const Color blushPink = Color(0xFFE8CCE0);
  static const Color warmPeach = Color(0xFFFBE4C6);
  static const Color peachAccent = Color(0xFFFB923C);
  static const Color peachLight = Color(0xFFFFF7ED);
  static const Color peachBorder = Color(0xFFFED7AA);

  // --- Surfaces & Neutral Canvas ---
  static const Color background = Color(0xFFF8F6FC); // Soft lavender-tinted white
  static const Color surface = Color(0xFFFFFFFF); // Pure white card
  static const Color border = Color(0xFFEDE5F5); // Subtle lavender-gray border
  static const Color borderSubtle = Color(0xFFF5EEFD);
  static const Color divider = Color(0xFFF3EDF9);

  // --- Typography / Text Colors ---
  static const Color textPrimary = Color(0xFF231934); // Deep Plum Charcoal / Dark Twilight
  static const Color textSecondary = Color(0xFF6E6282); // Muted Plum Gray
  static const Color textMuted = Color(0xFF9E93B3); // Soft Lavender-Slate

  // --- Semantic Status Colors ---
  /// Soft Mint/Emerald: "Available" status
  static const Color statusAvailableBg = Color(0xFFECFDF5);
  static const Color statusAvailableText = Color(0xFF065F46);
  static const Color statusAvailableBorder = Color(0xFFA7F3D0);
  static const Color statusAvailableIcon = Color(0xFF10B981);

  /// Soft Warm Amber / Sunlit Peach: "Pending" and "Reserved" badges
  static const Color statusPendingBg = Color(0xFFFEF3C7);
  static const Color statusPendingText = Color(0xFF92400E);
  static const Color statusPendingBorder = Color(0xFFFDE68A);
  static const Color statusPendingIcon = Color(0xFFF59E0B);

  /// Soft Lilac / Violet: "Active" loan and "Approved" status
  static const Color statusActiveBg = Color(0xFFF3EEFC);
  static const Color statusActiveText = Color(0xFF5B21B6);
  static const Color statusActiveBorder = Color(0xFFDDD6FE);
  static const Color statusActiveIcon = Color(0xFF7C69B8);

  /// Soft Rose / Coral: "Overdue", "Rejected", and "Faculty Only" alerts
  static const Color statusOverdueBg = Color(0xFFFFE4E6);
  static const Color statusOverdueText = Color(0xFF9F1239);
  static const Color statusOverdueBorder = Color(0xFFFECDD3);
  static const Color statusOverdueIcon = Color(0xFFE11D48);

  // Semantic aliases for error alerts
  static const Color errorRed = statusOverdueIcon;
  static const Color errorRedLight = statusOverdueBg;

  // Neutral dark
  static const Color slateDark = Color(0xFF231934);

  // --- Gradients ---
  /// Sleek lavender gradient for AppBars and Primary CTA buttons (#7C69B8 to #9B86D4)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C69B8), Color(0xFF9B86D4)],
  );

  /// Soft pastel mesh gradient blending lavender, blush pink, and warm peach
  static const LinearGradient meshGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB5A3DA),
      Color(0xFFE8CCE0),
      Color(0xFFFBE4C6),
    ],
  );

  /// Warm sunlit peach gradient
  static const LinearGradient warmPeachGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFB923C), Color(0xFFF59E0B)],
  );

  /// Helper to create a consistent gradient AppBar
  static PreferredSizeWidget gradientAppBar({
    required Widget title,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
    Widget? leading,
    bool automaticallyImplyLeading = true,
  }) {
    return AppBar(
      title: title,
      actions: actions,
      bottom: bottom,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: primaryGradient,
        ),
      ),
    );
  }

  /// Generates the unified ThemeData
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.light(
        primary: primary,
        onPrimary: Colors.white,
        secondary: primaryLight,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        error: statusOverdueIcon,
        onError: Colors.white,
        outline: border,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: statusOverdueIcon, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: primaryTint,
        elevation: 4,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return const TextStyle(
            color: textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primary, size: 24);
          }
          return const IconThemeData(color: textSecondary, size: 24);
        }),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      dividerColor: divider,
    );
  }
}
