class AppConstants {
  static const String appName = 'AI阅读器';
  static const String appVersion = '1.0.0';
  
  static const double defaultFontSize = 16.0;
  static const double defaultLineHeight = 1.6;
  
  static const Duration pageTransitionDuration = Duration(milliseconds: 600);
  static const Duration themeTransitionDuration = Duration(milliseconds: 400);
  static const Duration loadingDuration = Duration(milliseconds: 1200);
  
  static const int maxRecentDocuments = 10;
  static const int maxAnalysisHistory = 50;
  
  static const String hiveBoxDocuments = 'documents';
  static const String hiveBoxThemes = 'themes';
  static const String hiveBoxAnalysis = 'analysis';
}