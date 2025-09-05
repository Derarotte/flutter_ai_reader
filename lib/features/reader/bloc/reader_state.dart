import 'package:equatable/equatable.dart';
import '../../document/models/document.dart';
import '../models/bookmark.dart';

abstract class ReaderState extends Equatable {
  const ReaderState();

  @override
  List<Object?> get props => [];
}

class ReaderInitialState extends ReaderState {
  const ReaderInitialState();
}

class ReaderLoadingState extends ReaderState {
  final String documentId;

  const ReaderLoadingState(this.documentId);

  @override
  List<Object?> get props => [documentId];
}

class ReaderLoadedState extends ReaderState {
  final Document document;
  final int currentPage;
  final double zoomLevel;
  final bool isFullscreen;
  final String? selectedText;
  final int? selectionStartIndex;
  final int? selectionEndIndex;
  final List<Bookmark> bookmarks;
  final String pageAnimationType;

  const ReaderLoadedState({
    required this.document,
    this.currentPage = 0,
    this.zoomLevel = 1.0,
    this.isFullscreen = false,
    this.selectedText,
    this.selectionStartIndex,
    this.selectionEndIndex,
    this.bookmarks = const [],
    this.pageAnimationType = 'classic',
  });

  ReaderLoadedState copyWith({
    Document? document,
    int? currentPage,
    double? zoomLevel,
    bool? isFullscreen,
    String? selectedText,
    int? selectionStartIndex,
    int? selectionEndIndex,
    List<Bookmark>? bookmarks,
    String? pageAnimationType,
    bool clearSelection = false,
  }) {
    return ReaderLoadedState(
      document: document ?? this.document,
      currentPage: currentPage ?? this.currentPage,
      zoomLevel: zoomLevel ?? this.zoomLevel,
      isFullscreen: isFullscreen ?? this.isFullscreen,
      selectedText: clearSelection ? null : (selectedText ?? this.selectedText),
      selectionStartIndex: clearSelection ? null : (selectionStartIndex ?? this.selectionStartIndex),
      selectionEndIndex: clearSelection ? null : (selectionEndIndex ?? this.selectionEndIndex),
      bookmarks: bookmarks ?? this.bookmarks,
      pageAnimationType: pageAnimationType ?? this.pageAnimationType,
    );
  }

  bool get hasSelection => selectedText != null && selectedText!.isNotEmpty;
  double get progress => document.totalPages > 0 ? (currentPage + 1) / document.totalPages : 0.0;

  @override
  List<Object?> get props => [
        document,
        currentPage,
        zoomLevel,
        isFullscreen,
        selectedText,
        selectionStartIndex,
        selectionEndIndex,
        bookmarks,
        pageAnimationType,
      ];
}

class ReaderErrorState extends ReaderState {
  final String message;
  final String? details;

  const ReaderErrorState({
    required this.message,
    this.details,
  });

  @override
  List<Object?> get props => [message, details];
}