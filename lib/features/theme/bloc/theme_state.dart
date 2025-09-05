import 'package:equatable/equatable.dart';
import '../models/reader_theme.dart';

abstract class ThemeState extends Equatable {
  const ThemeState();

  @override
  List<Object?> get props => [];
}

class ThemeInitialState extends ThemeState {
  const ThemeInitialState();
}

class ThemeLoadingState extends ThemeState {
  const ThemeLoadingState();
}

class ThemeLoadedState extends ThemeState {
  final ReaderTheme currentTheme;
  final List<ReaderTheme> availableThemes;

  const ThemeLoadedState({
    required this.currentTheme,
    required this.availableThemes,
  });

  ThemeLoadedState copyWith({
    ReaderTheme? currentTheme,
    List<ReaderTheme>? availableThemes,
  }) {
    return ThemeLoadedState(
      currentTheme: currentTheme ?? this.currentTheme,
      availableThemes: availableThemes ?? this.availableThemes,
    );
  }

  @override
  List<Object?> get props => [currentTheme, availableThemes];
}

class ThemeChangingState extends ThemeState {
  final ReaderTheme fromTheme;
  final ReaderTheme toTheme;

  const ThemeChangingState({
    required this.fromTheme,
    required this.toTheme,
  });

  @override
  List<Object?> get props => [fromTheme, toTheme];
}

class ThemeErrorState extends ThemeState {
  final String message;
  final String? details;

  const ThemeErrorState({
    required this.message,
    this.details,
  });

  @override
  List<Object?> get props => [message, details];
}