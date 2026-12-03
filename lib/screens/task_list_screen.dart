import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/task_header.dart';
import '../widgets/add_task_button.dart';
import '../widgets/empty_state.dart';
import '../theme/app_theme.dart';
import '../models/task.dart';
import 'counter_screen.dart';

enum _Filter { all, pending, done }

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  _Filter _filter = _Filter.all;

  Future<void> _showAddDialog() async {
    final provider = context.read<TaskProvider>();

    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTaskDialog(),
    );

    if (title == null || !mounted || provider.isSaving) {
      return;
    }

    await provider.add(title);

    if (!mounted) return;

    if (provider.error == null) {
      setState(() => _filter = _Filter.all);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.error ?? 'Actividad registrada correctamente',
        ),
      ),
    );
  }

  Future<void> _showEditDialog(Task task) async {
    final provider = context.read<TaskProvider>();

    final title = await showDialog<String>(
      context: context,
      builder: (_) => _AddTaskDialog(
        initialTitle: task.title,
      ),
    );

    if (title == null || !mounted || provider.isSaving) {
      return;
    }

    await provider.update(task.id, title);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.error ?? 'Actividad actualizada correctamente',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final all = provider.tasks;

    final visible = switch (_filter) {
      _Filter.all => all,
      _Filter.pending => all.where((task) => !task.completed).toList(),
      _Filter.done => all.where((task) => task.completed).toList(),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planifica'),
        actions: [
          IconButton(
            tooltip: 'Ejemplo guiado',
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CounterScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Información',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'Planifica',
                applicationVersion: '1.0.0',
                children: const [
                  Text(
                    'Gestor de actividades desarrollado '
                    'con Flutter y Provider.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: AddTaskButton(
        onPressed: _showAddDialog,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Organiza tus actividades',
                    style: TextStyle(
                      color: AppTheme.textSoft,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              TaskHeader(
                pending: provider.pendingCount,
                total: all.length,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _TaskFilterButton(
                        label: 'Todas',
                        selected: _filter == _Filter.all,
                        onTap: () {
                          setState(() => _filter = _Filter.all);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _TaskFilterButton(
                        label: 'Pendientes',
                        selected: _filter == _Filter.pending,
                        onTap: () {
                          setState(() => _filter = _Filter.pending);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _TaskFilterButton(
                        label: 'Finalizadas',
                        selected: _filter == _Filter.done,
                        onTap: () {
                          setState(() => _filter = _Filter.done);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: visible.isEmpty
                    ? const EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                          bottom: 100,
                        ),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final task = visible[index];

                          return TaskCard(
                            key: ValueKey(task.id),
                            task: task,
                            onToggle: (id) async {
                              if (provider.isSaving) return;

                              await provider.toggle(id);

                              if (!context.mounted) return;

                              if (provider.error != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(provider.error!)),
                                );
                              }
                            },
                            onDelete: (id) async {
                              if (provider.isSaving) return;

                              await provider.remove(id);

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    provider.error ?? 'Actividad eliminada',
                                  ),
                                ),
                              );
                            },
                            onEdit: () => _showEditDialog(task),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTaskDialog extends StatefulWidget {
  final String? initialTitle;

  const _AddTaskDialog({
    this.initialTitle,
  });

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.initialTitle ?? '',
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(
        context,
        _controller.text.trim(),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTitle != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Editar actividad' : 'Registrar actividad',
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nombre de la tarea',
            hintText: 'Ej. Estudiar programación',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Escribe una actividad';
            }

            return null;
          },
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(
            isEditing ? 'Guardar cambios' : 'Guardar',
          ),
        ),
      ],
    );
  }
}

class _TaskFilterButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TaskFilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppTheme.primary : const Color(0xFFE0EBE8),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppTheme.textDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
