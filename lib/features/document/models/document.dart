import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import '../../../shared/models/document_format.dart';

part 'document.g.dart';

@HiveType(typeId: 0)
class Document extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String filePath;
  
  @HiveField(3)
  final DocumentFormat format;
  
  @HiveField(4)
  final DateTime createdAt;
  
  @HiveField(5)
  final DateTime lastAccessedAt;
  
  @HiveField(6)
  final int totalPages;
  
  @HiveField(7)
  final int currentPage;
  
  @HiveField(8)
  final double progress;
  
  @HiveField(9)
  final String? content;
  
  @HiveField(10)
  final Map<String, dynamic>? metadata;

  const Document({
    required this.id,
    required this.title,
    required this.filePath,
    required this.format,
    required this.createdAt,
    required this.lastAccessedAt,
    this.totalPages = 0,
    this.currentPage = 0,
    this.progress = 0.0,
    this.content,
    this.metadata,
  });

  Document copyWith({
    String? id,
    String? title,
    String? filePath,
    DocumentFormat? format,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    int? totalPages,
    int? currentPage,
    double? progress,
    String? content,
    Map<String, dynamic>? metadata,
  }) {
    return Document(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      format: format ?? this.format,
      createdAt: createdAt ?? this.createdAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      progress: progress ?? this.progress,
      content: content ?? this.content,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        filePath,
        format,
        createdAt,
        lastAccessedAt,
        totalPages,
        currentPage,
        progress,
        content,
        metadata,
      ];
}