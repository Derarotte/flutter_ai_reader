import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'reader_event.dart';
import 'reader_state.dart';
import '../models/bookmark.dart';
import '../../../core/services/storage_service.dart';

class ReaderBloc extends Bloc<ReaderEvent, ReaderState> {
  final Uuid _uuid = const Uuid();

  ReaderBloc() : super(const ReaderInitialState()) {
    on<InitializeReaderEvent>(_onInitializeReader);
    on<NextPageEvent>(_onNextPage);
    on<PreviousPageEvent>(_onPreviousPage);
    on<GoToPageEvent>(_onGoToPage);
    on<UpdateZoomEvent>(_onUpdateZoom);
    on<ToggleFullscreenEvent>(_onToggleFullscreen);
    on<TextSelectionChangedEvent>(_onTextSelectionChanged);
    on<ClearTextSelectionEvent>(_onClearTextSelection);
    on<AddBookmarkEvent>(_onAddBookmark);
    on<RemoveBookmarkEvent>(_onRemoveBookmark);
    on<ChangePageAnimationEvent>(_onChangePageAnimation);
  }

  Future<void> _onInitializeReader(
    InitializeReaderEvent event,
    Emitter<ReaderState> emit,
  ) async {
    emit(ReaderLoadingState(event.documentId));

    try {
      final document = StorageService.getDocument(event.documentId);
      if (document == null) {
        emit(const ReaderErrorState(
          message: '文档不存在',
          details: '无法找到指定的文档',
        ));
        return;
      }

      final bookmarks = StorageService.getBookmarksForDocument(event.documentId);

      emit(ReaderLoadedState(
        document: document,
        currentPage: document.currentPage,
        bookmarks: bookmarks,
      ));
    } catch (e) {
      emit(ReaderErrorState(
        message: '加载阅读器失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onNextPage(
    NextPageEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      final nextPage = currentState.currentPage + 1;
      
      if (nextPage < currentState.document.totalPages) {
        final updatedDocument = currentState.document.copyWith(
          currentPage: nextPage,
          progress: (nextPage + 1) / currentState.document.totalPages,
        );
        
        await StorageService.saveDocument(updatedDocument);
        
        emit(currentState.copyWith(
          document: updatedDocument,
          currentPage: nextPage,
        ));
      }
    }
  }

  Future<void> _onPreviousPage(
    PreviousPageEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      final previousPage = currentState.currentPage - 1;
      
      if (previousPage >= 0) {
        final updatedDocument = currentState.document.copyWith(
          currentPage: previousPage,
          progress: (previousPage + 1) / currentState.document.totalPages,
        );
        
        await StorageService.saveDocument(updatedDocument);
        
        emit(currentState.copyWith(
          document: updatedDocument,
          currentPage: previousPage,
        ));
      }
    }
  }

  Future<void> _onGoToPage(
    GoToPageEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      
      if (event.pageNumber >= 0 && event.pageNumber < currentState.document.totalPages) {
        final updatedDocument = currentState.document.copyWith(
          currentPage: event.pageNumber,
          progress: (event.pageNumber + 1) / currentState.document.totalPages,
        );
        
        await StorageService.saveDocument(updatedDocument);
        
        emit(currentState.copyWith(
          document: updatedDocument,
          currentPage: event.pageNumber,
        ));
      }
    }
  }

  Future<void> _onUpdateZoom(
    UpdateZoomEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      emit(currentState.copyWith(zoomLevel: event.zoomLevel));
    }
  }

  Future<void> _onToggleFullscreen(
    ToggleFullscreenEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      emit(currentState.copyWith(isFullscreen: !currentState.isFullscreen));
    }
  }

  Future<void> _onTextSelectionChanged(
    TextSelectionChangedEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      emit(currentState.copyWith(
        selectedText: event.selectedText,
        selectionStartIndex: event.startIndex,
        selectionEndIndex: event.endIndex,
      ));
    }
  }

  Future<void> _onClearTextSelection(
    ClearTextSelectionEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      emit(currentState.copyWith(clearSelection: true));
    }
  }

  Future<void> _onAddBookmark(
    AddBookmarkEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      
      try {
        final bookmark = Bookmark(
          id: _uuid.v4(),
          documentId: currentState.document.id,
          pageNumber: event.pageNumber,
          note: event.note,
          createdAt: DateTime.now(),
          selectedText: currentState.selectedText,
        );
        
        await StorageService.saveBookmark(bookmark);
        
        final updatedBookmarks = [...currentState.bookmarks, bookmark]
          ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
        
        emit(currentState.copyWith(bookmarks: updatedBookmarks));
      } catch (e) {
        // TODO: 处理错误
      }
    }
  }

  Future<void> _onRemoveBookmark(
    RemoveBookmarkEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      
      try {
        await StorageService.deleteBookmark(event.bookmarkId);
        
        final updatedBookmarks = currentState.bookmarks
            .where((bookmark) => bookmark.id != event.bookmarkId)
            .toList();
        
        emit(currentState.copyWith(bookmarks: updatedBookmarks));
      } catch (e) {
        // TODO: 处理错误
      }
    }
  }

  Future<void> _onChangePageAnimation(
    ChangePageAnimationEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state is ReaderLoadedState) {
      final currentState = state as ReaderLoadedState;
      emit(currentState.copyWith(pageAnimationType: event.animationType));
    }
  }
}