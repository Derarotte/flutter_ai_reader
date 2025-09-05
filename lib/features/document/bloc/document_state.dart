import 'package:equatable/equatable.dart';
import '../models/document.dart';

abstract class DocumentState extends Equatable {
  const DocumentState();

  @override
  List<Object?> get props => [];
}

class DocumentInitialState extends DocumentState {
  const DocumentInitialState();
}

class DocumentLoadingState extends DocumentState {
  const DocumentLoadingState();
}

class DocumentLoadedState extends DocumentState {
  final List<Document> documents;
  final List<Document> recentDocuments;
  final Document? selectedDocument;

  const DocumentLoadedState({
    required this.documents,
    required this.recentDocuments,
    this.selectedDocument,
  });

  DocumentLoadedState copyWith({
    List<Document>? documents,
    List<Document>? recentDocuments,
    Document? selectedDocument,
    bool clearSelectedDocument = false,
  }) {
    return DocumentLoadedState(
      documents: documents ?? this.documents,
      recentDocuments: recentDocuments ?? this.recentDocuments,
      selectedDocument: clearSelectedDocument ? null : (selectedDocument ?? this.selectedDocument),
    );
  }

  @override
  List<Object?> get props => [documents, recentDocuments, selectedDocument];
}

class DocumentErrorState extends DocumentState {
  final String message;
  final String? details;

  const DocumentErrorState({
    required this.message,
    this.details,
  });

  @override
  List<Object?> get props => [message, details];
}

class DocumentOpeningState extends DocumentState {
  final String filePath;

  const DocumentOpeningState(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class DocumentOpenedState extends DocumentState {
  final Document document;

  const DocumentOpenedState(this.document);

  @override
  List<Object?> get props => [document];
}