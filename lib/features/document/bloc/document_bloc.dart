import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'document_event.dart';
import 'document_state.dart';
import '../models/document.dart';
import '../../../shared/models/document_format.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';

class DocumentBloc extends Bloc<DocumentEvent, DocumentState> {
  final Uuid _uuid = const Uuid();

  DocumentBloc() : super(const DocumentInitialState()) {
    on<LoadDocumentsEvent>(_onLoadDocuments);
    on<OpenDocumentEvent>(_onOpenDocument);
    on<CloseDocumentEvent>(_onCloseDocument);
    on<UpdateDocumentProgressEvent>(_onUpdateDocumentProgress);
    on<DeleteDocumentEvent>(_onDeleteDocument);
    on<ClearRecentDocumentsEvent>(_onClearRecentDocuments);
    on<SelectDocumentEvent>(_onSelectDocument);
  }

  Future<void> _onLoadDocuments(
    LoadDocumentsEvent event,
    Emitter<DocumentState> emit,
  ) async {
    emit(const DocumentLoadingState());

    try {
      final documents = StorageService.getAllDocuments();
      final recentDocuments = _getRecentDocuments(documents);
      
      emit(DocumentLoadedState(
        documents: documents,
        recentDocuments: recentDocuments,
      ));
    } catch (e) {
      emit(DocumentErrorState(
        message: '加载文档失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onOpenDocument(
    OpenDocumentEvent event,
    Emitter<DocumentState> emit,
  ) async {
    emit(DocumentOpeningState(event.filePath));

    try {
      // TODO: 实现文档解析逻辑
      final document = Document(
        id: _uuid.v4(),
        title: _getFileNameFromPath(event.filePath),
        filePath: event.filePath,
        format: _getFormatFromPath(event.filePath),
        createdAt: DateTime.now(),
        lastAccessedAt: DateTime.now(),
        content: '这是一个示例文档内容。实际实现中，这里应该从文件中读取内容。',
        totalPages: 1,
      );

      await StorageService.saveDocument(document);
      emit(DocumentOpenedState(document));

      // 重新加载文档列表
      add(const LoadDocumentsEvent());
    } catch (e) {
      emit(DocumentErrorState(
        message: '打开文档失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onCloseDocument(
    CloseDocumentEvent event,
    Emitter<DocumentState> emit,
  ) async {
    if (state is DocumentLoadedState) {
      final currentState = state as DocumentLoadedState;
      emit(currentState.copyWith(clearSelectedDocument: true));
    }
  }

  Future<void> _onUpdateDocumentProgress(
    UpdateDocumentProgressEvent event,
    Emitter<DocumentState> emit,
  ) async {
    try {
      final document = StorageService.getDocument(event.documentId);
      if (document != null) {
        final updatedDocument = document.copyWith(
          currentPage: event.currentPage,
          progress: event.progress,
          lastAccessedAt: DateTime.now(),
        );
        await StorageService.saveDocument(updatedDocument);

        if (state is DocumentLoadedState) {
          final currentState = state as DocumentLoadedState;
          final updatedDocuments = currentState.documents
              .map((doc) => doc.id == event.documentId ? updatedDocument : doc)
              .toList();
          
          emit(currentState.copyWith(
            documents: updatedDocuments,
            selectedDocument: currentState.selectedDocument?.id == event.documentId 
                ? updatedDocument 
                : currentState.selectedDocument,
          ));
        }
      }
    } catch (e) {
      emit(DocumentErrorState(
        message: '更新文档进度失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteDocument(
    DeleteDocumentEvent event,
    Emitter<DocumentState> emit,
  ) async {
    try {
      await StorageService.deleteDocument(event.documentId);
      add(const LoadDocumentsEvent());
    } catch (e) {
      emit(DocumentErrorState(
        message: '删除文档失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onClearRecentDocuments(
    ClearRecentDocumentsEvent event,
    Emitter<DocumentState> emit,
  ) async {
    if (state is DocumentLoadedState) {
      final currentState = state as DocumentLoadedState;
      emit(currentState.copyWith(recentDocuments: []));
    }
  }

  Future<void> _onSelectDocument(
    SelectDocumentEvent event,
    Emitter<DocumentState> emit,
  ) async {
    if (state is DocumentLoadedState) {
      final currentState = state as DocumentLoadedState;
      
      // 更新最后访问时间
      final updatedDocument = event.document.copyWith(
        lastAccessedAt: DateTime.now(),
      );
      await StorageService.saveDocument(updatedDocument);
      
      emit(currentState.copyWith(selectedDocument: updatedDocument));
    }
  }

  List<Document> _getRecentDocuments(List<Document> documents) {
    final sortedDocuments = documents.toList()
      ..sort((a, b) => b.lastAccessedAt.compareTo(a.lastAccessedAt));
    
    return sortedDocuments.take(AppConstants.maxRecentDocuments).toList();
  }

  String _getFileNameFromPath(String filePath) {
    final parts = filePath.split('/');
    final fileName = parts.last;
    final extensionIndex = fileName.lastIndexOf('.');
    return extensionIndex > 0 ? fileName.substring(0, extensionIndex) : fileName;
  }

  _getFormatFromPath(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'txt':
        return DocumentFormat.txt;
      case 'md':
      case 'markdown':
        return DocumentFormat.markdown;
      case 'pdf':
        return DocumentFormat.pdf;
      case 'epub':
        return DocumentFormat.epub;
      case 'docx':
      case 'doc':
        return DocumentFormat.docx;
      default:
        return DocumentFormat.txt;
    }
  }
}

