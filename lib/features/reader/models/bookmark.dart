import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'bookmark.g.dart';

@HiveType(typeId: 3)
class Bookmark extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String documentId;
  
  @HiveField(2)
  final int pageNumber;
  
  @HiveField(3)
  final String? note;
  
  @HiveField(4)
  final DateTime createdAt;
  
  @HiveField(5)
  final String? selectedText;

  const Bookmark({
    required this.id,
    required this.documentId,
    required this.pageNumber,
    this.note,
    required this.createdAt,
    this.selectedText,
  });

  Bookmark copyWith({
    String? id,
    String? documentId,
    int? pageNumber,
    String? note,
    DateTime? createdAt,
    String? selectedText,
  }) {
    return Bookmark(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      pageNumber: pageNumber ?? this.pageNumber,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      selectedText: selectedText ?? this.selectedText,
    );
  }

  @override
  List<Object?> get props => [id, documentId, pageNumber, note, createdAt, selectedText];
}