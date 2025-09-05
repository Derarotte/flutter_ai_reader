import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/widgets/navigation_panel.dart';
import '../../../shared/widgets/reader_area.dart';
import '../../../shared/widgets/ai_analysis_panel.dart';
import '../../theme/bloc/theme_bloc.dart';
import '../../theme/bloc/theme_state.dart';
import '../../theme/bloc/theme_event.dart';

class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return Scaffold(
          body: const Row(
            children: [
              // 左侧文件导航 (25%)
              NavigationPanel(),
              
              // 中央阅读区域 (50%)
              ReaderArea(),
              
              // 右侧AI分析面板 (25%)
              AIAnalysisPanel(),
            ],
          ),
          floatingActionButton: _buildThemeToggle(context, themeState),
          floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
        );
      },
    );
  }

  Widget? _buildThemeToggle(BuildContext context, ThemeState themeState) {
    if (themeState is ThemeLoadedState) {
      return Container(
        margin: const EdgeInsets.only(top: 80),
        child: FloatingActionButton.small(
          onPressed: () => _showThemeSelector(context, themeState),
          tooltip: '切换主题',
          child: const Icon(Icons.palette),
        ),
      );
    }
    return null;
  }

  void _showThemeSelector(BuildContext context, ThemeLoadedState themeState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择主题'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: themeState.availableThemes.map((theme) {
              final isSelected = theme.id == themeState.currentTheme.id;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(theme.primaryColorValue),
                  radius: 12,
                ),
                title: Text(theme.displayName),
                trailing: isSelected ? const Icon(Icons.check) : null,
                onTap: isSelected
                    ? null
                    : () {
                        context.read<ThemeBloc>().add(ChangeThemeEvent(theme));
                        Navigator.of(context).pop();
                      },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}