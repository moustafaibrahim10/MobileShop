import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // iOS 18 Core System Palette
  static const Color iosSystemBlue = Color(0xFF007AFF);
  static const Color iosIndigo = Color(0xFF5856D6);
  static const Color iosTeal = Color(0xFF30B0C7);
  static const Color iosEmerald = Color(0xFF34C759);
  
  static const Color primary = Color(0xFF0F172A); // Deep Slate / iOS 18 Dark Accent
  static const Color primaryContainer = Color(0xFF1E293B);
  static const Color secondary = Color(0xFF0D9488); // Teal
  static const Color secondaryContainer = Color(0xFFCCFBF1);
  static const Color background = Color(0xFFF6F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  
  static const Color success = Color(0xFF34C759);
  static const Color successBg = Color(0xFFE8F8EE);
  static const Color warning = Color(0xFFFF9500);
  static const Color warningBg = Color(0xFFFFF4E5);
  static const Color error = Color(0xFFFF3B30);
  static const Color errorBg = Color(0xFFFFEBEA);

  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color shadow = Color(0x0A000000); // Diffused 4% shadow

  // iOS 18 Glassmorphism & Translucent Tokens
  static const Color glassLightBg = Color(0xC8FFFFFF); // ~78% White
  static const Color glassDarkBg = Color(0xA6000000);  // ~65% Black
  static const Color glassBorderLight = Color(0x33FFFFFF); // Ultra-thin 20% white border
  static const Color glassBorderDark = Color(0x1F000000);
  static const Color glassPillBg = Color(0x140F172A); // Translucent pill highlight
}
