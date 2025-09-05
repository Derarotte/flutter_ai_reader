import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/ai_analysis/bloc/ai_analysis_bloc.dart';
import '../../features/ai_analysis/bloc/ai_analysis_state.dart';
import '../../features/ai_analysis/bloc/ai_analysis_event.dart';
import '../../features/ai_analysis/models/analysis_request.dart';
import '../../features/reader/bloc/reader_bloc.dart';
import '../../features/reader/bloc/reader_state.dart';

class AIAnalysisPanel extends StatelessWidget {
  const AIAnalysisPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 350,
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _buildContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_fix_high,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          const Text(
            'AI分析',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          BlocBuilder<ReaderBloc, ReaderState>(
            builder: (context, readerState) {
              final hasSelection = readerState is ReaderLoadedState && readerState.hasSelection;
              return IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: hasSelection
                    ? () {
                        context.read<AIAnalysisBloc>().add(const LoadAnalysisHistoryEvent());
                      }
                    : null,
                tooltip: '刷新',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return BlocBuilder<AIAnalysisBloc, AIAnalysisState>(
      builder: (context, state) {
        return Column(
          children: [
            _buildAnalysisTypeSelector(context),
            Expanded(
              child: _buildAnalysisContent(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnalysisTypeSelector(BuildContext context) {
    return BlocBuilder<ReaderBloc, ReaderState>(
      builder: (context, readerState) {
        final hasSelection = readerState is ReaderLoadedState && readerState.hasSelection;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '分析类型',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AnalysisType.values.map((type) {
                  return _buildAnalysisTypeChip(
                    context,
                    type,
                    hasSelection,
                    readerState is ReaderLoadedState ? readerState.selectedText : null,
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalysisTypeChip(
    BuildContext context,
    AnalysisType type,
    bool hasSelection,
    String? selectedText,
  ) {
    return ActionChip(
      label: Text(type.displayName),
      onPressed: hasSelection && selectedText != null
          ? () {
              context.read<AIAnalysisBloc>().add(
                    AnalyzeTextEvent(
                      text: selectedText,
                      type: type,
                    ),
                  );
            }
          : null,
      backgroundColor: hasSelection
          ? Theme.of(context).primaryColor.withOpacity(0.1)
          : Theme.of(context).disabledColor.withOpacity(0.1),
      avatar: Icon(
        _getAnalysisTypeIcon(type),
        size: 16,
        color: hasSelection
            ? Theme.of(context).primaryColor
            : Theme.of(context).disabledColor,
      ),
    );
  }

  IconData _getAnalysisTypeIcon(AnalysisType type) {
    switch (type) {
      case AnalysisType.summary:
        return Icons.summarize;
      case AnalysisType.explain:
        return Icons.help_outline;
      case AnalysisType.translate:
        return Icons.translate;
      case AnalysisType.keywords:
        return Icons.label_outline;
      case AnalysisType.sentiment:
        return Icons.mood;
      case AnalysisType.question:
        return Icons.question_answer;
    }
  }

  Widget _buildAnalysisContent(BuildContext context, AIAnalysisState state) {
    if (state is AIAnalysisInitialState) {
      return _buildInitialContent(context);
    }

    if (state is AIAnalysisLoadingState) {
      return _buildLoadingContent(context, state);
    }

    if (state is AIAnalysisLoadedState) {
      return _buildLoadedContent(context, state);
    }

    if (state is AIAnalysisErrorState) {
      return _buildErrorContent(context, state);
    }

    return _buildInitialContent(context);
  }

  Widget _buildInitialContent(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.text_fields,
            size: 64,
            color: Theme.of(context).disabledColor,
          ),
          const SizedBox(height: 16),
          Text(
            '选择文本进行AI分析',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '在阅读区域选中任意文本\n然后选择分析类型',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).disabledColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingContent(BuildContext context, AIAnalysisLoadingState state) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  '正在分析...',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  state.request.type.displayName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                if (state.progressMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    state.progressMessage!,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              context.read<AIAnalysisBloc>().add(
                    CancelAnalysisEvent(state.request.id),
                  );
            },
            child: const Text('取消分析'),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadedContent(BuildContext context, AIAnalysisLoadedState state) {
    return Column(
      children: [
        if (state.selectedResult != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            child: _buildAnalysisResult(context, state.selectedResult!),
          ),
          const Divider(),
        ],
        if (state.history.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Text(
                  '分析历史',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    context.read<AIAnalysisBloc>().add(const ClearAnalysisHistoryEvent());
                  },
                  child: const Text('清空'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: state.history.length,
              itemBuilder: (context, index) {
                final result = state.history[index];
                return _buildHistoryItem(context, result);
              },
            ),
          ),
        ] else ...[
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 48,
                    color: Theme.of(context).disabledColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '暂无分析历史',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAnalysisResult(BuildContext context, result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getAnalysisTypeIcon(result.type),
                  size: 16,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  result.type.displayName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDuration(result.processingTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                result.originalText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              result.result,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, result) {
    return ListTile(
      leading: Icon(_getAnalysisTypeIcon(result.type)),
      title: Text(
        result.originalText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        result.result,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: PopupMenuButton(
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'view',
            child: Row(
              children: [
                Icon(Icons.visibility),
                SizedBox(width: 8),
                Text('查看'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red),
                SizedBox(width: 8),
                Text('删除', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
        onSelected: (value) {
          switch (value) {
            case 'view':
              context.read<AIAnalysisBloc>().add(SelectAnalysisResultEvent(result.id));
              break;
            case 'delete':
              context.read<AIAnalysisBloc>().add(DeleteAnalysisResultEvent(result.id));
              break;
          }
        },
      ),
      onTap: () {
        context.read<AIAnalysisBloc>().add(SelectAnalysisResultEvent(result.id));
      },
    );
  }

  Widget _buildErrorContent(BuildContext context, AIAnalysisErrorState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            '分析失败',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            state.message,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          if (state.details != null) ...[
            const SizedBox(height: 8),
            Text(
              state.details!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // TODO: 重试分析
            },
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}分${duration.inSeconds % 60}秒';
    } else {
      return '${duration.inSeconds}秒';
    }
  }
}