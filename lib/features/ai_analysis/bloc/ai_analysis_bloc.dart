import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'ai_analysis_event.dart';
import 'ai_analysis_state.dart';
import '../models/analysis_request.dart';
import '../models/analysis_result.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';

class AIAnalysisBloc extends Bloc<AIAnalysisEvent, AIAnalysisState> {
  final Uuid _uuid = const Uuid();

  AIAnalysisBloc() : super(const AIAnalysisInitialState()) {
    on<LoadAnalysisHistoryEvent>(_onLoadAnalysisHistory);
    on<AnalyzeTextEvent>(_onAnalyzeText);
    on<CancelAnalysisEvent>(_onCancelAnalysis);
    on<ClearAnalysisHistoryEvent>(_onClearAnalysisHistory);
    on<DeleteAnalysisResultEvent>(_onDeleteAnalysisResult);
    on<SelectAnalysisResultEvent>(_onSelectAnalysisResult);
  }

  Future<void> _onLoadAnalysisHistory(
    LoadAnalysisHistoryEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    try {
      final history = StorageService.getAllAnalysisResults()
          .take(AppConstants.maxAnalysisHistory)
          .toList();

      emit(AIAnalysisLoadedState(history: history));
    } catch (e) {
      emit(AIAnalysisErrorState(
        message: '加载分析历史失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onAnalyzeText(
    AnalyzeTextEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    final request = AnalysisRequest(
      id: _uuid.v4(),
      text: event.text,
      type: event.type,
      context: event.context,
      parameters: event.parameters,
      createdAt: DateTime.now(),
    );

    emit(AIAnalysisLoadingState(request: request));

    try {
      // 模拟AI分析过程
      await _simulateAIAnalysis(request, emit);
      
      final result = AnalysisResult(
        id: _uuid.v4(),
        requestId: request.id,
        originalText: request.text,
        result: _generateMockResult(request),
        type: request.type,
        createdAt: request.createdAt,
        completedAt: DateTime.now(),
        serviceName: 'MockAI',
        confidence: 0.85 + (DateTime.now().millisecond % 15) / 100,
      );

      await StorageService.saveAnalysisResult(result);
      
      emit(AIAnalysisCompletedState(result));
      
      // 重新加载历史记录
      add(const LoadAnalysisHistoryEvent());
    } catch (e) {
      emit(AIAnalysisErrorState(
        message: '分析失败',
        details: e.toString(),
        failedRequest: request,
      ));
    }
  }

  Future<void> _simulateAIAnalysis(
    AnalysisRequest request,
    Emitter<AIAnalysisState> emit,
  ) async {
    final messages = _getProgressMessages(request.type);
    
    for (int i = 0; i < messages.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      emit(AIAnalysisLoadingState(
        request: request,
        progressMessage: messages[i],
      ));
    }
  }

  List<String> _getProgressMessages(AnalysisType type) {
    switch (type) {
      case AnalysisType.summary:
        return ['分析文本结构...', '提取关键信息...', '生成摘要...'];
      case AnalysisType.explain:
        return ['理解文本含义...', '分析上下文...', '生成解释...'];
      case AnalysisType.translate:
        return ['识别源语言...', '分析语法结构...', '生成翻译...'];
      case AnalysisType.keywords:
        return ['分析词频...', '计算重要性...', '提取关键词...'];
      case AnalysisType.sentiment:
        return ['分析情感词汇...', '计算情感倾向...', '生成分析报告...'];
      case AnalysisType.question:
        return ['理解问题...', '搜索相关信息...', '生成回答...'];
    }
  }

  String _generateMockResult(AnalysisRequest request) {
    switch (request.type) {
      case AnalysisType.summary:
        return '这段文本主要讨论了...。核心观点包括：1) ...; 2) ...; 3) ...。总的来说，作者认为...';
      case AnalysisType.explain:
        return '这段文本的含义是...。其中涉及的概念包括...，在当前语境下，它表达了...的观点。';
      case AnalysisType.translate:
        return '翻译结果：${request.text.length > 50 ? '这是一个较长文本的翻译结果，包含了原文的主要信息和语义。' : '这是翻译后的文本内容。'}';
      case AnalysisType.keywords:
        return '关键词：人工智能、机器学习、深度学习、自然语言处理、数据分析';
      case AnalysisType.sentiment:
        return '情感分析结果：整体情感倾向为积极(75%)，中性(20%)，消极(5%)。文本表达了乐观和期待的情绪。';
      case AnalysisType.question:
        return '根据文本内容，这个问题的答案是...。具体来说，...。需要注意的是...。';
    }
  }

  Future<void> _onCancelAnalysis(
    CancelAnalysisEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    // 取消分析，返回到已加载状态
    add(const LoadAnalysisHistoryEvent());
  }

  Future<void> _onClearAnalysisHistory(
    ClearAnalysisHistoryEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    try {
      final allResults = StorageService.getAllAnalysisResults();
      for (final result in allResults) {
        await StorageService.deleteAnalysisResult(result.id);
      }
      
      emit(const AIAnalysisLoadedState(history: []));
    } catch (e) {
      emit(AIAnalysisErrorState(
        message: '清空历史记录失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteAnalysisResult(
    DeleteAnalysisResultEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    try {
      await StorageService.deleteAnalysisResult(event.resultId);
      add(const LoadAnalysisHistoryEvent());
    } catch (e) {
      emit(AIAnalysisErrorState(
        message: '删除分析结果失败',
        details: e.toString(),
      ));
    }
  }

  Future<void> _onSelectAnalysisResult(
    SelectAnalysisResultEvent event,
    Emitter<AIAnalysisState> emit,
  ) async {
    if (state is AIAnalysisLoadedState) {
      final currentState = state as AIAnalysisLoadedState;
      final selectedResult = currentState.history
          .where((result) => result.id == event.resultId)
          .firstOrNull;

      emit(currentState.copyWith(selectedResult: selectedResult));
    }
  }
}