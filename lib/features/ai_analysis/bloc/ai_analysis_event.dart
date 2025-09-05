import 'package:equatable/equatable.dart';
import '../models/analysis_request.dart';

abstract class AIAnalysisEvent extends Equatable {
  const AIAnalysisEvent();

  @override
  List<Object?> get props => [];
}

class LoadAnalysisHistoryEvent extends AIAnalysisEvent {
  const LoadAnalysisHistoryEvent();
}

class AnalyzeTextEvent extends AIAnalysisEvent {
  final String text;
  final AnalysisType type;
  final String? context;
  final Map<String, dynamic>? parameters;

  const AnalyzeTextEvent({
    required this.text,
    required this.type,
    this.context,
    this.parameters,
  });

  @override
  List<Object?> get props => [text, type, context, parameters];
}

class CancelAnalysisEvent extends AIAnalysisEvent {
  final String requestId;

  const CancelAnalysisEvent(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

class ClearAnalysisHistoryEvent extends AIAnalysisEvent {
  const ClearAnalysisHistoryEvent();
}

class DeleteAnalysisResultEvent extends AIAnalysisEvent {
  final String resultId;

  const DeleteAnalysisResultEvent(this.resultId);

  @override
  List<Object?> get props => [resultId];
}

class SelectAnalysisResultEvent extends AIAnalysisEvent {
  final String resultId;

  const SelectAnalysisResultEvent(this.resultId);

  @override
  List<Object?> get props => [resultId];
}