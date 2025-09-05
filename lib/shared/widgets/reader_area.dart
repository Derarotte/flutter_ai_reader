import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/reader/bloc/reader_bloc.dart';
import '../../features/reader/bloc/reader_state.dart';
import '../../features/reader/bloc/reader_event.dart';

class ReaderArea extends StatelessWidget {
  const ReaderArea({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 2,
      child: Container(
        decoration: BoxDecoration(
          border: Border.symmetric(
            vertical: BorderSide(
              color: Theme.of(context).dividerColor,
              width: 0.5,
            ),
          ),
        ),
        child: BlocBuilder<ReaderBloc, ReaderState>(
          builder: (context, state) {
            if (state is ReaderInitialState) {
              return _buildWelcomeScreen(context);
            }

            if (state is ReaderLoadingState) {
              return _buildLoadingScreen(context);
            }

            if (state is ReaderLoadedState) {
              return _buildReaderContent(context, state);
            }

            if (state is ReaderErrorState) {
              return _buildErrorScreen(context, state);
            }

            return _buildWelcomeScreen(context);
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_stories,
            size: 120,
            color: Theme.of(context).primaryColor.withOpacity(0.5),
          ),
          const SizedBox(height: 24),
          Text(
            '欢迎使用AI阅读器',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '请从左侧面板选择一个文档开始阅读',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFeatureCard(
                context,
                Icons.auto_fix_high,
                'AI分析',
                '选中文本即可进行智能分析',
              ),
              const SizedBox(width: 24),
              _buildFeatureCard(
                context,
                Icons.palette,
                '主题切换',
                '多种阅读主题，护眼更舒适',
              ),
              const SizedBox(width: 24),
              _buildFeatureCard(
                context,
                Icons.animation,
                '翻页动画',
                '精美的翻页效果，身临其境',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, IconData icon, String title, String description) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('正在加载文档...'),
        ],
      ),
    );
  }

  Widget _buildReaderContent(BuildContext context, ReaderLoadedState state) {
    return Column(
      children: [
        _buildToolbar(context, state),
        Expanded(
          child: _buildDocumentView(context, state),
        ),
        _buildBottomBar(context, state),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context, ReaderLoadedState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          Text(
            state.document.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: state.zoomLevel > 0.5
                ? () {
                    context.read<ReaderBloc>().add(
                          UpdateZoomEvent(state.zoomLevel - 0.1),
                        );
                  }
                : null,
          ),
          Text('${(state.zoomLevel * 100).round()}%'),
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: state.zoomLevel < 3.0
                ? () {
                    context.read<ReaderBloc>().add(
                          UpdateZoomEvent(state.zoomLevel + 0.1),
                        );
                  }
                : null,
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: Icon(
              state.isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
            ),
            onPressed: () {
              context.read<ReaderBloc>().add(const ToggleFullscreenEvent());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentView(BuildContext context, ReaderLoadedState state) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 800 * state.zoomLevel,
          ),
          child: SelectableText(
            state.document.content ?? '文档内容为空',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16 * state.zoomLevel,
              height: 1.6,
            ),
            onSelectionChanged: (selection, cause) {
              if (selection.isCollapsed == false) {
                final selectedText = state.document.content?.substring(
                      selection.start,
                      selection.end,
                    ) ??
                    '';
                context.read<ReaderBloc>().add(
                      TextSelectionChangedEvent(
                        selectedText: selectedText,
                        startIndex: selection.start,
                        endIndex: selection.end,
                      ),
                    );
              } else {
                context.read<ReaderBloc>().add(const ClearTextSelectionEvent());
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, ReaderLoadedState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: state.currentPage > 0
                ? () {
                    context.read<ReaderBloc>().add(const PreviousPageEvent());
                  }
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '第 ${state.currentPage + 1} 页',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (state.document.totalPages > 0) ...[
                      Text(
                        ' / ${state.document.totalPages} 页',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                if (state.document.totalPages > 0)
                  LinearProgressIndicator(
                    value: state.progress,
                    backgroundColor: Colors.grey[300],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: state.currentPage < state.document.totalPages - 1
                ? () {
                    context.read<ReaderBloc>().add(const NextPageEvent());
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen(BuildContext context, ReaderErrorState state) {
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
            '文档加载失败',
            style: Theme.of(context).textTheme.headlineSmall,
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
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // TODO: 重新加载文档
            },
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }
}