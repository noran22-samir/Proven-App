
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../cubit/my_project_cubit.dart';
import '../../cubit/my_project_state.dart';
import '../widgets/edit_project_sheet.dart';
import '../widgets/project_card.dart';
import '../../../../../core/theme/colors.dart';

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key, this.onAddProject});

  /// زرار "Add your first project" بيقلب لتاب Add في الـ shell
  final VoidCallback? onAddProject;

  static const _titles = ['All', 'Pending', 'Approved', 'Rejected'];
  static const _dots = <Color?>[null, Colors.amber, Colors.green, Colors.red];

  static Color _statusColor(String s) {
    switch (s) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.redAccent;
      case 'Archived':
        return Colors.grey;
      case 'Unpublished':
        return Colors.orange;
      default:
        return Colors.amber;
    }
  }

  List<Map<String, dynamic>> _visible(MyProjectCubit c) {
    if (c.selectedIndex == 0) return c.projects;
    final s = _titles[c.selectedIndex];
    return c.projects.where((p) => p['status'] == s).toList();
  }

  int _count(MyProjectCubit c, int filter) => filter == 0
      ? c.projects.length
      : c.projects.where((p) => p['status'] == _titles[filter]).length;

  Future<bool> _confirmDelete(BuildContext context, String title) async {
    final p = context.palette;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.card,
        title: Text(
          'Delete project?',
          style: TextStyle(color: p.text),
        ),
        content: Text(
          '"$title" will be removed permanently. This can not be undone.',
          style: TextStyle(color: p.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: p.accent)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyProjectCubit(),
      child: BlocBuilder<MyProjectCubit, MyProjectState>(
        builder: (context, state) {
          final cubit = context.read<MyProjectCubit>();
          final p = context.palette;

          return Scaffold(
            backgroundColor: p.bg,
            appBar: AppBar(
              backgroundColor: p.bg,
              foregroundColor: p.text,
              title: Row(
                children: [
                  Text(
                    'My Projects',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${cubit.projects.length} Total',
                      style: TextStyle(
                        color: p.muted,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => showSearch(
                    context: context,
                    delegate: ProjectSearchDelegate(cubit.projects),
                  ),
                ),
              ],
            ),
            body: _body(context, cubit, state),
          );
        },
      ),
    );
  }

  Widget _body(
    BuildContext context,
    MyProjectCubit cubit,
    MyProjectState state,
  ) {
    final p = context.palette;

    if (state is MyProjectLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is MyProjectError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            state.errorMessage,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted),
          ),
        ),
      );
    }

    if (cubit.projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.rocket_launch_outlined,
                size: 56,
                color: p.accent,
              ),
              const SizedBox(height: 14),
              Text(
                'No projects yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Add your graduation project and companies can start buying it after admin review.',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted, height: 1.4),
              ),
              if (onAddProject != null) ...[
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onAddProject,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add your first project'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandNavy,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final shown = _visible(cubit);

    return Column(
      children: [
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            itemCount: _titles.length,
            itemBuilder: (_, i) => _FilterChip(
              title: _titles[i],
              count: _count(cubit, i),
              dot: _dots[i],
              selected: cubit.selectedIndex == i,
              onTap: () => cubit.changeFilter(i),
            ),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? Center(
                  child: Text(
                    'No projects in this filter',
                    style: TextStyle(color: p.muted),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final item = shown[i];
                    final status = '${item['status']}';
                    final color = _statusColor(status);

                    return ProjectCard(
                      title: item['title'],
                      category: item['category'],
                      price: item['price'],
                      status: status,
                      statusColor: color,
                      statusBgColor: color.withValues(alpha: 0.15),
                      subText: item['subText'],
                      subTextColor: status == 'Approved' ? Colors.green : null,
                      coverIcon: Icons.inventory_2_outlined,
                      imageUrl: item['image'],
                      rejectionReason: item['reason'],
                      onEdit: () => EditProjectSheet.show(context, cubit, item),
                      onResubmit: status == 'Rejected'
                          ? () => EditProjectSheet.show(context, cubit, item)
                          : null,
                      onDelete: () async {
                        final ok = await _confirmDelete(
                          context,
                          '${item['title']}',
                        );
                        if (!ok || !context.mounted) return;
                        final err = await cubit.deleteProject(item['id']);
                        if (err != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(err)),
                          );
                        }
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.title,
    required this.count,
    required this.dot,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final int count;
  final Color? dot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.headerStart : p.card.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? p.accent : p.border.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : p.muted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.2)
                    : p.bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: selected ? Colors.white : p.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectSearchDelegate extends SearchDelegate {
  ProjectSearchDelegate(this.projects);

  final List<Map<String, dynamic>> projects;

  @override
  ThemeData appBarTheme(BuildContext context) {
    final p = context.palette;
    final base = Theme.of(context);

    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: p.card,
        foregroundColor: p.text,
        iconTheme: IconThemeData(color: p.text),
        titleTextStyle: TextStyle(
          color: p.text,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: p.text,
        displayColor: p.text,
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        hintStyle: TextStyle(color: p.muted),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildSuggestions(BuildContext context) {
    final p = context.palette;
    final q = query.toLowerCase();
    final results = projects
        .where((p) => '${p['title']}'.toLowerCase().contains(q))
        .toList();

    if (results.isEmpty) {
      return Center(
        child: Text(
          'No matching projects',
          style: TextStyle(color: p.muted),
        ),
      );
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (_, i) => ListTile(
        title: Text(
          '${results[i]['title']}',
          style: TextStyle(color: p.text),
        ),
        subtitle: Text(
          '${results[i]['status']}',
          style: TextStyle(color: p.muted),
        ),
        trailing: Text(
          '${results[i]['price']}',
          style: TextStyle(color: p.accent),
        ),
        onTap: () => close(context, null),
      ),
    );
  }

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);
}
