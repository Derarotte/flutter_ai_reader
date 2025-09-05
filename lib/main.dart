import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/services/storage_service.dart';
import 'core/constants/app_constants.dart';
import 'features/document/bloc/document_bloc.dart';
import 'features/document/bloc/document_event.dart';
import 'features/reader/bloc/reader_bloc.dart';
import 'features/theme/bloc/theme_bloc.dart';
import 'features/theme/bloc/theme_event.dart';
import 'features/theme/bloc/theme_state.dart';
import 'features/ai_analysis/bloc/ai_analysis_bloc.dart';
import 'features/ai_analysis/bloc/ai_analysis_event.dart';
import 'features/reader/widgets/reader_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化存储服务
  await StorageService.initialize();
  
  runApp(const AIReaderApp());
}

class AIReaderApp extends StatelessWidget {
  const AIReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ThemeBloc()..add(const LoadThemeEvent()),
        ),
        BlocProvider(
          create: (context) => DocumentBloc()..add(const LoadDocumentsEvent()),
        ),
        BlocProvider(
          create: (context) => ReaderBloc(),
        ),
        BlocProvider(
          create: (context) => AIAnalysisBloc()..add(const LoadAnalysisHistoryEvent()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: _buildThemeData(themeState),
            home: const ReaderScreen(),
          );
        },
      ),
    );
  }

  ThemeData _buildThemeData(ThemeState themeState) {
    if (themeState is ThemeLoadedState) {
      final readerTheme = themeState.currentTheme;
      return ThemeData(
        colorScheme: readerTheme.colorScheme,
        textTheme: readerTheme.textTheme,
        useMaterial3: true,
        cardTheme: CardTheme(
          color: readerTheme.surfaceColor,
          elevation: 2,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: readerTheme.primaryColor,
          foregroundColor: readerTheme.onPrimaryColor,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: readerTheme.primaryColor,
          foregroundColor: readerTheme.onPrimaryColor,
        ),
      );
    }
    
    // 默认主题
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B4513)),
      useMaterial3: true,
    );
  }
}
