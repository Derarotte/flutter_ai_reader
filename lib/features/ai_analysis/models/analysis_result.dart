import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'analysis_request.dart';

part 'analysis_result.g.dart';

@HiveType(typeId: 2)
class AnalysisResult extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String requestId;
  
  @HiveField(2)
  final String originalText;
  
  @HiveField(3)
  final String result;
  
  @HiveField(4)
  final AnalysisType type;
  
  @HiveField(5)
  final DateTime createdAt;
  
  @HiveField(6)
  final DateTime completedAt;
  
  @HiveField(7)
  final String? serviceName;
  
  @HiveField(8)
  final Map<String, dynamic>? metadata;
  
  @HiveField(9)
  final double? confidence;

  const AnalysisResult({
    required this.id,
    required this.requestId,
    required this.originalText,
    required this.result,
    required this.type,
    required this.createdAt,
    required this.completedAt,
    this.serviceName,
    this.metadata,
    this.confidence,
  });

  Duration get processingTime => completedAt.difference(createdAt);

  AnalysisResult copyWith({
    String? id,
    String? requestId,
    String? originalText,
    String? result,
    AnalysisType? type,
    DateTime? createdAt,
    DateTime? completedAt,
    String? serviceName,
    Map<String, dynamic>? metadata,
    double? confidence,
  }) {
    return AnalysisResult(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      originalText: originalText ?? this.originalText,
      result: result ?? this.result,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      serviceName: serviceName ?? this.serviceName,
      metadata: metadata ?? this.metadata,
      confidence: confidence ?? this.confidence,
    );
  }

  @override
  List<Object?> get props => [
        id,
        requestId,
        originalText,
        result,
        type,
        createdAt,
        completedAt,
        serviceName,
        metadata,
        confidence,
      ];
}