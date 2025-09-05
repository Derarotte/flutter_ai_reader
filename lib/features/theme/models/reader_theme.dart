import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'reader_theme.g.dart';

enum PaperTexture {
  vintage,    // 羊皮纸
  modern,     // 现代纸张
  linen,      // 亚麻纹理
  digital,    // 数字屏幕
}

@HiveType(typeId: 1)
class ReaderTheme extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String displayName;
  
  @HiveField(3)
  final bool isDark;
  
  @HiveField(4)
  final int primaryColorValue;
  
  @HiveField(5)
  final int backgroundColorValue;
  
  @HiveField(6)
  final int surfaceColorValue;
  
  @HiveField(7)
  final int onPrimaryColorValue;
  
  @HiveField(8)
  final int onBackgroundColorValue;
  
  @HiveField(9)
  final int onSurfaceColorValue;
  
  @HiveField(10)
  final String fontFamily;
  
  @HiveField(11)
  final double fontSize;
  
  @HiveField(12)
  final double lineHeight;
  
  @HiveField(13)
  final PaperTexture paperTexture;

  const ReaderTheme({
    required this.id,
    required this.name,
    required this.displayName,
    required this.isDark,
    required this.primaryColorValue,
    required this.backgroundColorValue,
    required this.surfaceColorValue,
    required this.onPrimaryColorValue,
    required this.onBackgroundColorValue,
    required this.onSurfaceColorValue,
    this.fontFamily = 'Serif',
    this.fontSize = 16.0,
    this.lineHeight = 1.6,
    this.paperTexture = PaperTexture.modern,
  });

  // 颜色属性
  Color get primaryColor => Color(primaryColorValue);
  Color get backgroundColor => Color(backgroundColorValue);
  Color get surfaceColor => Color(surfaceColorValue);
  Color get onPrimaryColor => Color(onPrimaryColorValue);
  Color get onBackgroundColor => Color(onBackgroundColorValue);
  Color get onSurfaceColor => Color(onSurfaceColorValue);

  ColorScheme get colorScheme => ColorScheme(
    brightness: isDark ? Brightness.dark : Brightness.light,
    primary: primaryColor,
    onPrimary: onPrimaryColor,
    secondary: primaryColor,
    onSecondary: onPrimaryColor,
    surface: surfaceColor,
    onSurface: onSurfaceColor,
    error: isDark ? Colors.redAccent : Colors.red,
    onError: Colors.white,
  );

  TextTheme get textTheme => TextTheme(
    headlineLarge: TextStyle(
      fontSize: fontSize + 12,
      fontWeight: FontWeight.bold,
      fontFamily: fontFamily,
      color: onBackgroundColor,
    ),
    headlineMedium: TextStyle(
      fontSize: fontSize + 8,
      fontWeight: FontWeight.w600,
      fontFamily: fontFamily,
      color: onBackgroundColor,
    ),
    bodyLarge: TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      fontFamily: fontFamily,
      color: onBackgroundColor,
    ),
    bodyMedium: TextStyle(
      fontSize: fontSize - 2,
      height: lineHeight,
      fontFamily: fontFamily,
      color: onBackgroundColor.withOpacity(0.8),
    ),
  );

  ReaderTheme copyWith({
    String? id,
    String? name,
    String? displayName,
    bool? isDark,
    int? primaryColorValue,
    int? backgroundColorValue,
    int? surfaceColorValue,
    int? onPrimaryColorValue,
    int? onBackgroundColorValue,
    int? onSurfaceColorValue,
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    PaperTexture? paperTexture,
  }) {
    return ReaderTheme(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      isDark: isDark ?? this.isDark,
      primaryColorValue: primaryColorValue ?? this.primaryColorValue,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      surfaceColorValue: surfaceColorValue ?? this.surfaceColorValue,
      onPrimaryColorValue: onPrimaryColorValue ?? this.onPrimaryColorValue,
      onBackgroundColorValue: onBackgroundColorValue ?? this.onBackgroundColorValue,
      onSurfaceColorValue: onSurfaceColorValue ?? this.onSurfaceColorValue,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      paperTexture: paperTexture ?? this.paperTexture,
    );
  }

  // 预设主题
  static ReaderTheme get classic => const ReaderTheme(
    id: 'classic',
    name: 'classic',
    displayName: '经典主题',
    isDark: false,
    primaryColorValue: 0xFF8B4513, // 棕色
    backgroundColorValue: 0xFFF5F5DC, // 米黄色
    surfaceColorValue: 0xFFFFFFFF, // 白色
    onPrimaryColorValue: 0xFFFFFFFF,
    onBackgroundColorValue: 0xFF2F1B14, // 深棕色文字
    onSurfaceColorValue: 0xFF2F1B14,
    paperTexture: PaperTexture.vintage,
  );

  static ReaderTheme get dark => const ReaderTheme(
    id: 'dark',
    name: 'dark',
    displayName: '夜间主题',
    isDark: true,
    primaryColorValue: 0xFF64B5F6,
    backgroundColorValue: 0xFF1A1A1A,
    surfaceColorValue: 0xFF2D2D2D,
    onPrimaryColorValue: 0xFF000000,
    onBackgroundColorValue: 0xFFE0E0E0,
    onSurfaceColorValue: 0xFFE0E0E0,
    paperTexture: PaperTexture.digital,
  );

  static ReaderTheme get modern => const ReaderTheme(
    id: 'modern',
    name: 'modern',
    displayName: '现代主题',
    isDark: false,
    primaryColorValue: 0xFF2196F3,
    backgroundColorValue: 0xFFFFFFFF,
    surfaceColorValue: 0xFFF5F5F5,
    onPrimaryColorValue: 0xFFFFFFFF,
    onBackgroundColorValue: 0xFF212121,
    onSurfaceColorValue: 0xFF212121,
    paperTexture: PaperTexture.modern,
  );

  static ReaderTheme get sepia => const ReaderTheme(
    id: 'sepia',
    name: 'sepia',
    displayName: '护眼主题',
    isDark: false,
    primaryColorValue: 0xFF8D6E63,
    backgroundColorValue: 0xFFFDF5E6,
    surfaceColorValue: 0xFFF5E6D3,
    onPrimaryColorValue: 0xFFFFFFFF,
    onBackgroundColorValue: 0xFF5D4037,
    onSurfaceColorValue: 0xFF5D4037,
    paperTexture: PaperTexture.linen,
  );

  static List<ReaderTheme> get presetThemes => [
    classic,
    dark,
    modern,
    sepia,
  ];

  @override
  List<Object?> get props => [
    id,
    name,
    displayName,
    isDark,
    primaryColorValue,
    backgroundColorValue,
    surfaceColorValue,
    onPrimaryColorValue,
    onBackgroundColorValue,
    onSurfaceColorValue,
    fontFamily,
    fontSize,
    lineHeight,
    paperTexture,
  ];
}