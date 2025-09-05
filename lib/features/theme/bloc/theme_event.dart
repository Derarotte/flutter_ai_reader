import 'package:equatable/equatable.dart';
import '../models/reader_theme.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

class LoadThemeEvent extends ThemeEvent {
  const LoadThemeEvent();
}

class ChangeThemeEvent extends ThemeEvent {
  final ReaderTheme theme;

  const ChangeThemeEvent(this.theme);

  @override
  List<Object?> get props => [theme];
}

class UpdateFontSizeEvent extends ThemeEvent {
  final double fontSize;

  const UpdateFontSizeEvent(this.fontSize);

  @override
  List<Object?> get props => [fontSize];
}

class UpdateLineHeightEvent extends ThemeEvent {
  final double lineHeight;

  const UpdateLineHeightEvent(this.lineHeight);

  @override
  List<Object?> get props => [lineHeight];
}

class ResetThemeEvent extends ThemeEvent {
  const ResetThemeEvent();
}