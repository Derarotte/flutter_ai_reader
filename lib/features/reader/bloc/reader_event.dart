import 'package:equatable/equatable.dart';

abstract class ReaderEvent extends Equatable {
  const ReaderEvent();

  @override
  List<Object?> get props => [];
}

class InitializeReaderEvent extends ReaderEvent {
  final String documentId;

  const InitializeReaderEvent(this.documentId);

  @override
  List<Object?> get props => [documentId];
}

class NextPageEvent extends ReaderEvent {
  const NextPageEvent();
}

class PreviousPageEvent extends ReaderEvent {
  const PreviousPageEvent();
}

class GoToPageEvent extends ReaderEvent {
  final int pageNumber;

  const GoToPageEvent(this.pageNumber);

  @override
  List<Object?> get props => [pageNumber];
}

class UpdateZoomEvent extends ReaderEvent {
  final double zoomLevel;

  const UpdateZoomEvent(this.zoomLevel);

  @override
  List<Object?> get props => [zoomLevel];
}

class ToggleFullscreenEvent extends ReaderEvent {
  const ToggleFullscreenEvent();
}

class TextSelectionChangedEvent extends ReaderEvent {
  final String selectedText;
  final int startIndex;
  final int endIndex;

  const TextSelectionChangedEvent({
    required this.selectedText,
    required this.startIndex,
    required this.endIndex,
  });

  @override
  List<Object?> get props => [selectedText, startIndex, endIndex];
}

class ClearTextSelectionEvent extends ReaderEvent {
  const ClearTextSelectionEvent();
}

class AddBookmarkEvent extends ReaderEvent {
  final int pageNumber;
  final String? note;

  const AddBookmarkEvent({
    required this.pageNumber,
    this.note,
  });

  @override
  List<Object?> get props => [pageNumber, note];
}

class RemoveBookmarkEvent extends ReaderEvent {
  final String bookmarkId;

  const RemoveBookmarkEvent(this.bookmarkId);

  @override
  List<Object?> get props => [bookmarkId];
}

class ChangePageAnimationEvent extends ReaderEvent {
  final String animationType;

  const ChangePageAnimationEvent(this.animationType);

  @override
  List<Object?> get props => [animationType];
}