import 'package:flutter/material.dart';

/// EmergenC visual tokens.
///
/// Red is reserved for critical, SOS and destructive states. Amber means
/// pending, blue means responding/en route, emerald is the system color.
class EcColors {
  EcColors._();

  static const emerald950 = Color(0xFF042616);
  static const emerald900 = Color(0xFF052F1C);
  static const emerald800 = Color(0xFF084326);
  static const emerald700 = Color(0xFF0A5B2F);
  static const emerald600 = Color(0xFF0E7A3E);
  static const emerald500 = Color(0xFF15984F);
  static const emerald300 = Color(0xFF7FD3A1);
  static const emerald200 = Color(0xFFB9E8CA);
  static const emerald100 = Color(0xFFDCF3E4);
  static const emerald50 = Color(0xFFF0FAF3);

  static const ink = Color(0xFF122019);
  static const ink2 = Color(0xFF33463B);
  static const muted = Color(0xFF6B7B70);
  static const muted2 = Color(0xFF8A998F);
  static const line = Color(0xFFDFEAE3);
  static const line2 = Color(0xFFECF3EE);
  static const surface = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFF4F8F5);
  static const canvasAlt = Color(0xFFF7FAF8);

  static const red = Color(0xFFD32F2F);
  static const red700 = Color(0xFFA52222);
  static const redSoft = Color(0xFFFDECEC);
  static const redLine = Color(0xFFF3C4C4);

  static const amber = Color(0xFFB45309);
  static const amber800 = Color(0xFF8A4B06);
  static const amberSoft = Color(0xFFFEF3C7);
  static const amberLine = Color(0xFFF3DBA0);

  static const blue = Color(0xFF1D4ED8);
  static const blue800 = Color(0xFF1E3A8A);
  static const blueSoft = Color(0xFFE4EDFF);
  static const blueLine = Color(0xFFC6D7F8);

  static const violet = Color(0xFF6D28D9);
  static const violetSoft = Color(0xFFF5E8FF);
  static const violetLine = Color(0xFFE4CDF7);

  // Cluster palette — consistent everywhere.
  static const med = Color(0xFF0F766E);
  static const medSoft = Color(0xFFDDF4F1);
  static const fire = Color(0xFFC2410C);
  static const fireSoft = Color(0xFFFFEDD9);
  static const peace = Color(0xFF3730A3);
  static const peaceSoft = Color(0xFFE7E7FB);
  static const disaster = Color(0xFF1D4ED8);
  static const disasterSoft = Color(0xFFE3ECFF);
  static const road = Color(0xFFA16207);
  static const roadSoft = Color(0xFFFBF0CF);
  static const welfare = Color(0xFF7E22CE);
  static const welfareSoft = Color(0xFFF5E8FF);

  static const shadow = Color(0x120D2A1B);
  static const deepOverlay = Color(0xD9061D11);

  // -------------------------------------------------------------------------
  // Tahanan-inspired surface system
  // -------------------------------------------------------------------------

  /// Page canvas. A barely-green paper white, warmed by the ambient orbs.
  static const bg = Color(0xFFF3F9F5);
  static const bgTop = Color(0xFFFFFFFF);
  static const bgTopMint = Color(0xFFEFFAF3);
  static const bgBottom = Color(0xFFE7F5EC);

  /// Card + sheet surfaces.
  static const surface2 = Color(0xFFF2FAF5);
  static const surfaceGlass = Color(0xF2FFFFFF);
  static const mint = Color(0xFFEAF9F0);
  static const mintDeep = Color(0xFFD3F3DF);
  static const hairline = Color(0xFFEDF5F0);
  static const border = Color(0xFFE4EFE8);
  static const borderStrong = Color(0xFFCFE2D6);

  /// Deep-emerald hero text.
  static const heroText = Color(0xFFFFFFFF);
  static const heroMuted = Color(0xFFC9E2D5);

  /// Soft ink steps used across premium cards.
  static const inkSoft = Color(0xFF4A6354);
  static const mutedSoft = Color(0xFF9BB3A5);
  static const lime = Color(0xFFC7F26A);
  static const limeDeep = Color(0xFFA3D84A);
  static const teal = Color(0xFF14B8A6);
  static const sky = Color(0xFF38BDF8);

  static const shadowSoft = Color(0x0A0B1F14);
  static const shadowPanel = Color(0x120B1F14);
  static const shadowStrong = Color(0x1F0B1F14);

  // SOS specifically stays unmistakably red, with a mint-compatible soft fill.
  static const sos = Color(0xFFD92D20);
  static const sosDeep = Color(0xFFB42318);
  static const sosSoft = Color(0xFFFEE4E2);
  static const sosLine = Color(0xFFF9C6C1);
}
