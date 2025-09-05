import 'package:equatable/equatable.dart';
import '../models/analysis_result.dart';
import '../models/analysis_request.dart';

abstract class AIAnalysisState extends Equatable {
  const AIAnalysisState();

  @override
  List<Object?> get props => [];
}

class AIAnalysisInitialState extends AIAnalysisState {
  const AIAnalysisInitialState();
}

class AIAnalysisLoadedState extends AIAnalysisState {
  final List<AnalysisResult> history;
  final AnalysisResult? selectedResult;
  final AnalysisRequest? activeRequest;

  const AIAnalysisLoadedState({
    required this.history,
    this.selectedResult,
    this.activeRequest,
  });

  AIAnalysisLoadedState copyWith({
    List<AnalysisResult>? history,
    AnalysisResult? selectedResult,
    AnalysisRequest? activeRequest,
    bool clearSelectedResult = false,
    bool clearActiveRequest = false,
  }) {
    return AIAnalysisLoadedState(
      history: history ?? this.history,
      selectedResult: clearSelectedResult ? null : (selectedResult ?? this.selectedResult),
      activeRequest: clearActiveRequest ? null : (activeRequest ?? this.activeRequest),
    );
  }

  @override
  List<Object?> get props => [history, selectedResult, activeRequest];
}

class AIAnalysisLoadingState extends AIAnalysisState {
  final AnalysisRequest request;
  final String? progressMessage;

  const AIAnalysisLoadingState({
    required this.request,
    this.progressMessage,
  });

  @override
  List<Object?> get props => [request, progressMessage];
}

class AIAnalysisCompletedState extends AIAnalysisState {
  final AnalysisResult result;

  const AIAnalysisCompletedState(this.result);

  @override
  List<Object?> get props => [result];
}

class AIAnalysisErrorState extends AIAnalysisState {
  final String message;
  final String? details;
  final AnalysisRequest? failedRequest;

  const AIAnalysisErrorState({
    required this.message,
    this.details,
    this.failedRequest,
  });

  @override
  List<Object?> get props => [message, details, failedRequest];
}