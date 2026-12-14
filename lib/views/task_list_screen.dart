import 'package:flutter/material.dart';
import '../models/task.dart';
import '../viewmodels/task_view_model.dart';
import 'add_task_page.dart';

class TaskListScreen extends StatelessWidget {
  final TaskViewModel viewModel;

  const TaskListScreen({
    super.key,
    required this.viewModel,
  });

  Future<void> _openAddTask(BuildContext context) async {
    final String? title = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const AddTaskPage(),
      ),
    );

    if (!context.mounted || title == null) {
      return;
    }

    await viewModel.addTask(title);
  }

  Future<void> _handleDismiss(BuildContext context, Task task) async {
    await viewModel.deleteTask(task.id);
    if (!context.mounted) {
      return;
    }

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Tâche « ${task.title} » supprimée'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () {
            viewModel.undoDelete();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusTask — Mes tâches'),
        actions: [
          IconButton(
            onPressed: () => viewModel.syncRemoteTasks(),
            tooltip: 'Synchroniser',
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddTask(context),
        tooltip: 'Ajouter une tâche',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (BuildContext context, Widget? child) {
            if (viewModel.isLoading && viewModel.tasks.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final List<Task> visibleTasks = viewModel.filteredTasks;

            return Column(
              children: [
                if (viewModel.errorMessage != null)
                  MaterialBanner(
                    content: Text(viewModel.errorMessage!),
                    actions: [
                      TextButton(
                        onPressed: () => viewModel.syncRemoteTasks(),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progression',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${viewModel.completedCount} / ${viewModel.totalCount} terminées',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<TaskFilter>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      segments: const <ButtonSegment<TaskFilter>>[
                        ButtonSegment<TaskFilter>(
                          value: TaskFilter.all,
                          label: Text(
                            'Toutes',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                        ButtonSegment<TaskFilter>(
                          value: TaskFilter.pending,
                          label: Text(
                            'À faire',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                        ButtonSegment<TaskFilter>(
                          value: TaskFilter.completed,
                          label: Text(
                            'Terminées',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ],
                      selected: <TaskFilter>{viewModel.filter},
                      onSelectionChanged: (Set<TaskFilter> selection) {
                        viewModel.setFilter(selection.first);
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: visibleTasks.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'Aucune tâche pour ce filtre.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: visibleTasks.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Task task = visibleTasks[index];
                            return Dismissible(
                              key: ValueKey<String>(task.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) => _handleDismiss(context, task),
                              child: ListTile(
                                title: Text(
                                  task.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    decoration: task.done
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                trailing: Icon(
                                  task.done
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  semanticLabel:
                                      task.done ? 'Terminée' : 'À faire',
                                ),
                                onTap: () => viewModel.toggle(task.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}