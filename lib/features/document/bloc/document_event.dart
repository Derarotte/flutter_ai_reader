import 'package:equatable/equatable.dart';
import '../models/document.dart';

abstract class DocumentEvent extends Equatable {
  const DocumentEvent();

  @override
  List<Object?> get props => [];
}

class LoadDocumentsEvent extends DocumentEvent {
  const LoadDocumentsEvent();
}

class OpenDocumentEvent extends DocumentEvent {
  final String filePath;

  const OpenDocumentEvent(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class CloseDocumentEvent extends DocumentEvent {
  final String documentId;

  const CloseDocumentEvent(this.documentId);

  @override
  List<Object?> get props => [documentId];
}

class UpdateDocumentProgressEvent extends DocumentEvent {
  final String documentId;
  final int currentPage;
  final double progress;

  const UpdateDocumentProgressEvent({
    required this.documentId,
    required this.currentPage,
    required this.progress,
  });

  @override
  List<Object?> get props => [documentId, currentPage, progress];
}

class DeleteDocumentEvent extends DocumentEvent {
  final String documentId;

  const DeleteDocumentEvent(this.documentId);

  @override
  List<Object?> get props => [documentId];
}

class ClearRecentDocumentsEvent extends DocumentEvent {
  const ClearRecentDocumentsEvent();
}

class SelectDocumentEvent extends DocumentEvent {
  final Document document;

  const SelectDocumentEvent(this.document);

  @override
  List<Object?> get props => [document];
}