import 'package:flutter_bloc/flutter_bloc.dart';
import 'theme_event.dart';
import 'theme_state.dart';
import '../models/reader_theme.dart';
import '../../../core/services/storage_service.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(const ThemeInitialState()) {
    on<LoadThemeEvent>(_onLoadTheme);
    on<ChangeThemeEvent>(_onChangeTheme);
    on<UpdateFontSizeEvent>(_onUpdateFontSize);
    on<UpdateLineHeightEvent>(_onUpdateLineHeight);
    on<ResetThemeEvent>(_onResetTheme);
  }

  Future<void> _onLoadTheme(
    LoadThemeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    emit(const ThemeLoadingState());

    try {
      // 加载保存的主题
      final savedThemeId = StorageService.getSetting<String>('current_theme', 'classic');
      final savedThemes = StorageService.getAllThemes();
      
      // 如果没有保存的主题，使用预设主题
      final availableThemes = savedThemes.isEmpty ? ReaderTheme.presetThemes : savedThemes;
      
      // 确保预设主题已保存
      if (savedThemes.isEmpty) {
        for (final theme in ReaderTheme.presetThemes) {
          await StorageService.saveTheme(theme);
        }
      }
      
      // 找到当前主题
      ReaderTheme currentTheme = availableThemes.firstWhere(
        (theme) => theme.id == savedThemeId,
        orElse: () => ReaderTheme.classic,
      );
      
      // 加载用户自定义的字体设置
      final fontSize = StorageService.getSetting<double>('font_size', currentTheme.fontSize);
      final lineHeight = StorageService.getSetting<double>('line_height', currentTheme.lineHeight);
      
      if (fontSize != currentTheme.fontSize || lineHeight != currentTheme.lineHeight) {
        currentTheme = currentTheme.copyWith(
          fontSize: fontSize,
          lineHeight: lineHeight,
        );
      }

      emit(ThemeLoadedState(
        currentTheme: currentTheme,
        availableThemes: availableThemes,
      ));
    } catch (e) {
      emit(ThemeErrorState(
        message: '加载主题失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onChangeTheme(
    ChangeThemeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    if (state is ThemeLoadedState) {
      final currentState = state as ThemeLoadedState;
      
      try {
        // 显示切换动画状态
        emit(ThemeChangingState(
          fromTheme: currentState.currentTheme,
          toTheme: event.theme,
        ));
        
        // 模拟切换动画延迟
        await Future.delayed(const Duration(milliseconds: 300));
        
        // 保存新主题
        await StorageService.saveSetting('current_theme', event.theme.id);
        
        emit(currentState.copyWith(currentTheme: event.theme));
      } catch (e) {
        emit(ThemeErrorState(
          message: '切换主题失败',
          details: e.toString(),
        ));
      }
    }
  }

  Future<void> _onUpdateFontSize(
    UpdateFontSizeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    if (state is ThemeLoadedState) {
      final currentState = state as ThemeLoadedState;
      
      try {
        final updatedTheme = currentState.currentTheme.copyWith(
          fontSize: event.fontSize,
        );
        
        await StorageService.saveSetting('font_size', event.fontSize);
        
        emit(currentState.copyWith(currentTheme: updatedTheme));
      } catch (e) {
        emit(ThemeErrorState(
          message: '更新字体大小失败',
          details: e.toString(),
        ));
      }
    }
  }

  Future<void> _onUpdateLineHeight(
    UpdateLineHeightEvent event,
    Emitter<ThemeState> emit,
  ) async {
    if (state is ThemeLoadedState) {
      final currentState = state as ThemeLoadedState;
      
      try {
        final updatedTheme = currentState.currentTheme.copyWith(
          lineHeight: event.lineHeight,
        );
        
        await StorageService.saveSetting('line_height', event.lineHeight);
        
        emit(currentState.copyWith(currentTheme: updatedTheme));
      } catch (e) {
        emit(ThemeErrorState(
          message: '更新行高失败',
          details: e.toString(),
        ));
      }
    }
  }

  Future<void> _onResetTheme(
    ResetThemeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    try {
      await StorageService.saveSetting('current_theme', 'classic');
      await StorageService.saveSetting('font_size', null);
      await StorageService.saveSetting('line_height', null);
      
      add(const LoadThemeEvent());
    } catch (e) {
      emit(ThemeErrorState(
        message: '重置主题失败',
        details: e.toString(),
      ));
    }
  }
}