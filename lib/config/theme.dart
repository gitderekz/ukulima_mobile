// lib/config/theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF22C55E),
      brightness: Brightness.light,
    ),
    fontFamily: 'Poppins',
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF22C55E), width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF22C55E),
      brightness: Brightness.dark,
    ),
    fontFamily: 'Poppins',
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey.shade900,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade800),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF22C55E), width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

// lib/config/theme.dart
// Complete updated theme with webapp-matching dark mode
// import 'package:flutter/material.dart';
//
// class AppTheme {
//   // 🔥 Webapp color constants
//   static const Color _lightBackground = Color(0xFFFFFFFF);
//   static const Color _lightForeground = Color(0xFF0A0A0A);
//   static const Color _lightCard = Color(0xFFFFFFFF);
//   static const Color _lightPrimary = Color(0xFF030213);
//   static const Color _lightSecondary = Color(0xFFF2F2F4);
//   static const Color _lightMuted = Color(0xFFECECF0);
//   static const Color _lightMutedForeground = Color(0xFF717182);
//   static const Color _lightAccent = Color(0xFFE9EBEF);
//   static const Color _lightBorder = Color(0x1A000000);
//   static const Color _lightInputBackground = Color(0xFFF3F3F5);
//
//   static const Color _darkBackground = Color(0xFF1A1A1A); // oklch(0.145 0 0)
//   static const Color _darkForeground = Color(0xFFF5F5F5); // oklch(0.985 0 0)
//   static const Color _darkCard = Color(0xFF1A1A1A);
//   static const Color _darkPrimary = Color(0xFFF5F5F5);
//   static const Color _darkPrimaryForeground = Color(0xFF2D2D2D);
//   static const Color _darkSecondary = Color(0xFF3D3D3D); // oklch(0.269 0 0)
//   static const Color _darkMuted = Color(0xFF3D3D3D);
//   static const Color _darkMutedForeground = Color(0xFFA0A0A0); // oklch(0.708 0 0)
//   static const Color _darkAccent = Color(0xFF3D3D3D);
//   static const Color _darkBorder = Color(0xFF3D3D3D);
//   static const Color _darkInputBackground = Color(0xFF2D2D2D);
//
//   static ThemeData lightTheme = ThemeData(
//     useMaterial3: true,
//     brightness: Brightness.light,
//     fontFamily: 'Poppins',
//
//     // 🔥 Core Colors
//     scaffoldBackgroundColor: _lightBackground,
//     colorScheme: const ColorScheme.light(
//       brightness: Brightness.light,
//       primary: _lightPrimary,
//       onPrimary: Colors.white,
//       primaryContainer: Color(0xFFE8E8F0),
//       onPrimaryContainer: _lightPrimary,
//       secondary: _lightSecondary,
//       onSecondary: _lightPrimary,
//       surface: _lightBackground,
//       onSurface: _lightForeground,
//       surfaceVariant: _lightInputBackground,
//       onSurfaceVariant: _lightMutedForeground,
//       outline: _lightBorder,
//       error: Color(0xFFD4183D),
//       onError: Colors.white,
//     ),
//
//     // 🔥 Card Theme
//     cardTheme: CardThemeData(
//       elevation: 0,
//       color: _lightCard,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(color: _lightBorder),
//       ),
//     ),
//
//     // 🔥 AppBar Theme
//     appBarTheme: const AppBarTheme(
//       elevation: 0,
//       centerTitle: true,
//       scrolledUnderElevation: 0,
//       backgroundColor: _lightBackground,
//       foregroundColor: _lightForeground,
//     ),
//
//     // 🔥 Input Decoration Theme
//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: _lightInputBackground,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: _lightBorder),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: const BorderSide(color: _lightPrimary, width: 2),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: const BorderSide(color: Color(0xFFD4183D)),
//       ),
//       labelStyle: TextStyle(color: _lightMutedForeground),
//       hintStyle: TextStyle(color: _lightMutedForeground.withOpacity(0.7)),
//     ),
//
//     // 🔥 Button Themes
//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         elevation: 0,
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         backgroundColor: _lightPrimary,
//         foregroundColor: Colors.white,
//         textStyle: const TextStyle(
//           fontWeight: FontWeight.w500,
//           fontSize: 14,
//         ),
//       ),
//     ),
//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         side: BorderSide(color: _lightBorder),
//         foregroundColor: _lightPrimary,
//       ),
//     ),
//
//     // 🔥 Navigation Bar Theme
//     navigationBarTheme: NavigationBarThemeData(
//       elevation: 0,
//       backgroundColor: _lightBackground,
//       indicatorColor: _lightPrimary.withOpacity(0.1),
//       surfaceTintColor: Colors.transparent,
//     ),
//
//     // 🔥 Tab Bar Theme
//     tabBarTheme: TabBarThemeData(
//       labelColor: _lightPrimary,
//       unselectedLabelColor: _lightMutedForeground,
//       indicatorColor: _lightPrimary,
//     ),
//
//     // 🔥 Divider Theme
//     dividerTheme: DividerThemeData(
//       color: _lightBorder,
//       thickness: 1,
//     ),
//
//     // 🔥 Chip Theme
//     chipTheme: ChipThemeData(
//       backgroundColor: _lightSecondary,
//       selectedColor: _lightPrimary.withOpacity(0.1),
//       labelStyle: const TextStyle(fontSize: 12),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//     ),
//
//     // 🔥 Dialog Theme
//     dialogTheme: DialogThemeData(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       backgroundColor: _lightBackground,
//     ),
//
//     // 🔥 Bottom Sheet Theme
//     bottomSheetTheme: BottomSheetThemeData(
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       backgroundColor: _lightBackground,
//     ),
//
//     // 🔥 SnackBar Theme
//     snackBarTheme: SnackBarThemeData(
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//     ),
//   );
//
//   static ThemeData darkTheme = ThemeData(
//     useMaterial3: true,
//     brightness: Brightness.dark,
//     fontFamily: 'Poppins',
//
//     // 🔥 Core Colors - Matching Webapp Dark Mode
//     scaffoldBackgroundColor: _darkBackground,
//     colorScheme: const ColorScheme.dark(
//       brightness: Brightness.dark,
//       primary: _darkPrimary,
//       onPrimary: _darkPrimaryForeground,
//       primaryContainer: Color(0xFF2D2D2D),
//       onPrimaryContainer: _darkForeground,
//       secondary: _darkSecondary,
//       onSecondary: _darkForeground,
//       surface: _darkBackground,
//       onSurface: _darkForeground,
//       surfaceVariant: _darkInputBackground,
//       onSurfaceVariant: _darkMutedForeground,
//       outline: _darkBorder,
//       error: Color(0xFFB84D5A), // oklch(0.396 0.141 25.723)
//       onError: Color(0xFFE8909A), // oklch(0.637 0.237 25.331)
//     ),
//
//     // 🔥 Card Theme
//     cardTheme: CardThemeData(
//       elevation: 0,
//       color: _darkCard,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(color: _darkBorder),
//       ),
//     ),
//
//     // 🔥 AppBar Theme
//     appBarTheme: const AppBarTheme(
//       elevation: 0,
//       centerTitle: true,
//       scrolledUnderElevation: 0,
//       backgroundColor: _darkBackground,
//       foregroundColor: _darkForeground,
//     ),
//
//     // 🔥 Input Decoration Theme
//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: _darkInputBackground,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: _darkBorder),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: const BorderSide(color: _darkPrimary, width: 2),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: const BorderSide(color: Color(0xFFB84D5A)),
//       ),
//       labelStyle: TextStyle(color: _darkMutedForeground),
//       hintStyle: TextStyle(color: _darkMutedForeground.withOpacity(0.7)),
//     ),
//
//     // 🔥 Button Themes
//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         elevation: 0,
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         backgroundColor: _darkPrimary,
//         foregroundColor: _darkPrimaryForeground,
//         textStyle: const TextStyle(
//           fontWeight: FontWeight.w500,
//           fontSize: 14,
//         ),
//       ),
//     ),
//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         side: BorderSide(color: _darkBorder),
//         foregroundColor: _darkForeground,
//       ),
//     ),
//
//     // 🔥 Navigation Bar Theme
//     navigationBarTheme: NavigationBarThemeData(
//       elevation: 0,
//       backgroundColor: _darkBackground,
//       indicatorColor: _darkPrimary.withOpacity(0.15),
//       surfaceTintColor: Colors.transparent,
//       labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
//     ),
//
//     // 🔥 Tab Bar Theme
//     tabBarTheme: TabBarThemeData(
//       labelColor: _darkForeground,
//       unselectedLabelColor: _darkMutedForeground,
//       indicatorColor: _darkPrimary,
//     ),
//
//     // 🔥 Divider Theme
//     dividerTheme: DividerThemeData(
//       color: _darkBorder,
//       thickness: 1,
//     ),
//
//     // 🔥 Chip Theme
//     chipTheme: ChipThemeData(
//       backgroundColor: _darkSecondary,
//       selectedColor: _darkPrimary.withOpacity(0.2),
//       labelStyle: const TextStyle(fontSize: 12, color: _darkForeground),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//     ),
//
//     // 🔥 Dialog Theme
//     dialogTheme: DialogThemeData(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       backgroundColor: _darkCard,
//     ),
//
//     // 🔥 Bottom Sheet Theme
//     bottomSheetTheme: BottomSheetThemeData(
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       backgroundColor: _darkBackground,
//     ),
//
//     // 🔥 SnackBar Theme
//     snackBarTheme: SnackBarThemeData(
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       backgroundColor: _darkSecondary,
//       contentTextStyle: const TextStyle(color: _darkForeground),
//     ),
//
//     // 🔥 Switch Theme
//     switchTheme: SwitchThemeData(
//       thumbColor: WidgetStateProperty.resolveWith((states) {
//         if (states.contains(WidgetState.selected)) return _darkForeground;
//         return _darkMutedForeground;
//       }),
//       trackColor: WidgetStateProperty.resolveWith((states) {
//         if (states.contains(WidgetState.selected)) return _darkPrimary.withOpacity(0.5);
//         return Color(0xFF565A60); // switch-background equivalent
//       }),
//     ),
//
//     // 🔥 Checkbox Theme
//     checkboxTheme: CheckboxThemeData(
//       fillColor: WidgetStateProperty.resolveWith((states) {
//         if (states.contains(WidgetState.selected)) return _darkPrimary;
//         return Colors.transparent;
//       }),
//       checkColor: WidgetStateProperty.all(_darkBackground),
//       side: BorderSide(color: _darkBorder),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
//     ),
//
//     // 🔥 Radio Theme
//     radioTheme: RadioThemeData(
//       fillColor: WidgetStateProperty.resolveWith((states) {
//         if (states.contains(WidgetState.selected)) return _darkPrimary;
//         return _darkMutedForeground;
//       }),
//     ),
//
//     // 🔥 Slider Theme
//     sliderTheme: SliderThemeData(
//       activeTrackColor: _darkPrimary,
//       inactiveTrackColor: _darkBorder,
//       thumbColor: _darkForeground,
//       overlayColor: _darkPrimary.withOpacity(0.2),
//     ),
//
//     // 🔥 Progress Indicator Theme
//     progressIndicatorTheme: ProgressIndicatorThemeData(
//       color: _darkPrimary,
//       linearTrackColor: _darkBorder,
//       circularTrackColor: _darkBorder,
//     ),
//
//     // 🔥 Tooltip Theme
//     tooltipTheme: TooltipThemeData(
//       decoration: BoxDecoration(
//         color: _darkSecondary,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       textStyle: const TextStyle(color: _darkForeground),
//     ),
//   );
// }