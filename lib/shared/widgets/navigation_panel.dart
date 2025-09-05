import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/document/bloc/document_event.dart';
import '../../features/document/bloc/document_state.dart';
import '../../features/document/bloc/document_bloc.dart';
import '../../features/document/models/document.dart';

class NavigationPanel extends StatelessWidget {
  const NavigationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _buildDocumentList(context),
          ),
          _buildFooter(context),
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
          const Icon(Icons.book),
          const SizedBox(width: 8),
          const Text(
            'AI阅读器',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openDocument(context),
            tooltip: '打开文档',
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentList(BuildContext context) {
    return BlocBuilder<DocumentBloc, DocumentState>(
      builder: (context, state) {
        if (state is DocumentLoadingState) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state is DocumentLoadedState) {
          if (state.documents.isEmpty) {
            return _buildEmptyState(context);
          }

          return Column(
            children: [
              if (state.recentDocuments.isNotEmpty) ...[
                _buildSectionHeader('最近文档'),
                ...state.recentDocuments.map(
                  (doc) => _buildDocumentItem(context, doc, isRecent: true),
                ),
                const SizedBox(height: 16),
              ],
              _buildSectionHeader('所有文档'),
              Expanded(
                child: ListView.builder(
                  itemCount: state.documents.length,
                  itemBuilder: (context, index) {
                    return _buildDocumentItem(context, state.documents[index]);
                  },
                ),
              ),
            ],
          );
        }

        if (state is DocumentErrorState) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<DocumentBloc>().add(const LoadDocumentsEvent());
                  },
                  child: const Text('重试'),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 64,
            color: Theme.of(context).disabledColor,
          ),
          const SizedBox(height: 16),
          Text(
            '暂无文档',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击右上角的"+"按钮\n添加您的第一个文档',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _openDocument(context),
            icon: const Icon(Icons.add),
            label: const Text('打开文档'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildDocumentItem(BuildContext context, Document document, {bool isRecent = false}) {
    return ListTile(
      leading: Icon(_getDocumentIcon(document.format)),
      title: Text(
        document.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            document.format.displayName,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (document.progress > 0)
            LinearProgressIndicator(
              value: document.progress,
              backgroundColor: Colors.grey[300],
            ),
        ],
      ),
      trailing: PopupMenuButton(
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'open',
            child: Row(
              children: [
                Icon(Icons.open_in_new),
                SizedBox(width: 8),
                Text('打开'),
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
            case 'open':
              context.read<DocumentBloc>().add(SelectDocumentEvent(document));
              break;
            case 'delete':
              _deleteDocument(context, document);
              break;
          }
        },
      ),
      onTap: () {
        context.read<DocumentBloc>().add(SelectDocumentEvent(document));
      },
    );
  }

  Widget _buildFooter(BuildContext context) {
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
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                // TODO: 打开设置页面
              },
              icon: const Icon(Icons.settings),
              label: const Text('设置'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDocumentIcon(format) {
    switch (format.toString()) {
      case 'DocumentFormat.pdf':
        return Icons.picture_as_pdf;
      case 'DocumentFormat.epub':
        return Icons.menu_book;
      case 'DocumentFormat.txt':
        return Icons.text_snippet;
      case 'DocumentFormat.markdown':
        return Icons.text_fields;
      case 'DocumentFormat.docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  void _openDocument(BuildContext context) {
    // TODO: 实现文件选择器
  }

  void _deleteDocument(BuildContext context, Document document) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除文档'),
        content: Text('确定要删除文档"${document.title}"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<DocumentBloc>().add(DeleteDocumentEvent(document.id));
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}