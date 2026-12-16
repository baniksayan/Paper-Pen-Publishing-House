import 'package:flutter/material.dart';

/// Editorial bookstore palette defined for Paper Pen Publishing House.
abstract final class AppColors {
  /// Main Warm Ivory canvas background.
  static const Color warmIvory = Color(0xFFFAF6EE);

  /// Soft Cream alternating section surface.
  static const Color softCream = Color(0xFFF3ECE0);

  /// Elevated paper card surface.
  static const Color paperWhite = Color(0xFFFFFDF9);

  /// Deep Burgundy primary brand accent.
  static const Color deepBurgundy = Color(0xFF6B2231);

  /// Darker Burgundy for interactive hover/pressed states.
  static const Color deepBurgundyDark = Color(0xFF4E1622);

  /// Muted Rose secondary accent (safe for headings/decor on dark charcoal >=4.7:1).
  static const Color mutedRose = Color(0xFFB47B7D);

  /// High-contrast light rose ink for body/caption text on dark charcoal (7.34:1).
  static const Color mutedRoseLightOnDark = Color(0xFFD9A7A9);

  /// Soft rose tint for tags and notice highlights.
  static const Color mutedRoseSoft = Color(0xFFF4E7E7);

  /// Warm Brown supporting literary tone.
  static const Color warmBrown = Color(0xFF7A5642);

  /// Subtle sand hairline border color for decorative containers.
  static const Color borderSand = Color(0xFFE2D6C5);

  /// Accessible interactive border color (>= 3.5:1 on Warm Ivory & Paper White).
  static const Color borderInteractive = Color(0xFF8C7A6B);

  /// Primary Charcoal typography ink.
  static const Color charcoal = Color(0xFF241E1C);

  /// Secondary readable ink for captions and muted copy.
  static const Color charcoalMuted = Color(0xFF574D47);

  /// Muted Sage highlight accent (WCAG AA compliant on light surfaces).
  static const Color mutedSage = Color(0xFF4E6B58);

  /// Soft Sage badge background.
  static const Color mutedSageSoft = Color(0xFFE9EFEA);

  /// Botanical green used specifically for WhatsApp enquiry actions.
  static const Color whatsappGreen = Color(0xFF1F6E4A);
}
