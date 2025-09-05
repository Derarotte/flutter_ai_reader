import 'package:equatable/equatable.dart';

enum AnalysisType {
  summary,      // 内容总结
  explain,      // 内容解释
  translate,    // 翻译
  keywords,     // 关键词提取
  sentiment,    // 情感分析
  question,     // 问答
}

class AnalysisRequest extends Equatable {
  final String id;
  final String text;
  final AnalysisType type;
  final String? context;
  final Map<String, dynamic>? parameters;
  final DateTime createdAt;

  const AnalysisRequest({
    required this.id,
    required this.text,
    required this.type,
    this.context,
    this.parameters,
    required this.createdAt,
  });

  AnalysisRequest copyWith({
    String? id,
    String? text,
    AnalysisType? type,
    String? context,
    Map<String, dynamic>? parameters,
    DateTime? createdAt,
  }) {
    return AnalysisRequest(
      id: id ?? this.id,
      text: text ?? this.text,
      type: type ?? this.type,
      context: context ?? this.context,
      parameters: parameters ?? this.parameters,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, text, type, context, parameters, createdAt];
}

extension AnalysisTypeExtension on AnalysisType {
  String get displayName {
    switch (this) {
      case AnalysisType.summary:
        return '内容总结';
      case AnalysisType.explain:
        return '内容解释';
      case AnalysisType.translate:
        return '翻译';
      case AnalysisType.keywords:
        return '关键词提取';
      case AnalysisType.sentiment:
        return '情感分析';
      case AnalysisType.question:
        return '问答';
    }
  }

  String get prompt {
    switch (this) {
      case AnalysisType.summary:
        return '请总结以下内容的要点：';
      case AnalysisType.explain:
        return '请解释以下内容：';
      case AnalysisType.translate:
        return '请将以下内容翻译成中文：';
      case AnalysisType.keywords:
        return '请提取以下内容的关键词：';
      case AnalysisType.sentiment:
        return '请分析以下内容的情感倾向：';
      case AnalysisType.question:
        return '请回答关于以下内容的问题：';
    }
  }
}