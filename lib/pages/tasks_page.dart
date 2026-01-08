import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  final SupabaseClient supabase = Supabase.instance.client;

  late final Stream<List<Map<String, dynamic>>> _tasksStream;

  @override
  void initState() {
    super.initState();
    final user = supabase.auth.currentUser;

    _tasksStream = supabase
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('uuid', user!.id);
  }

  /// Add Task
  Future<void> _addTask() async {
    await supabase.from('tasks').insert({
      'title': _controller.text,
      'is_done': false,
      'uuid': supabase.auth.currentUser!.id,
    });
    _controller.clear();
  }

  /// Update Task
  Future<void> _updateTask(int id) async {
    await supabase
        .from('tasks')
        .update({'title': _controller.text})
        .eq('id', id);
    _controller.clear();
  }

  /// Toggle status
  Future<void> _toggleTask(int id, bool value) async {
    await supabase.from('tasks').update({'is_done': !value}).eq('id', id);
  }

  /// Delete task
  Future<void> _deleteTask(int id) async {
    await supabase.from('tasks').delete().eq('id', id);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Tasks"),
        backgroundColor: Colors.blueGrey,
      ),

      body: StreamBuilder(
        stream: _tasksStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!;

          if (tasks.isEmpty) {
            return const Center(child: Text("No tasks found"));
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Checkbox(
                    value: task['is_done'],
                    onChanged: (_) {
                      _toggleTask(task['id'], task['is_done']);
                    },
                  ),
                  title: Text(
                    task['title'],
                    style: TextStyle(
                      decoration: task['is_done']
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _controller.text = task['title'];
                          showDialog(
                            context: context,
                            builder: (_) => _editDialog(task['id']),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => _deleteDialog(task['id']),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueGrey,
        child: const Icon(Icons.add),
        onPressed: () {
          showDialog(context: context, builder: (_) => _addDialog());
        },
      ),
    );
  }

  /// Dialogs
  SimpleDialog _addDialog() => SimpleDialog(
    title: const Text("Add Task"),
    contentPadding: const EdgeInsets.all(20),
    children: [
      Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          validator: (v) =>
              v == null || v.isEmpty ? "Task cannot be empty" : null,
        ),
      ),
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _addTask();
            _snack("Task Added");
          }
        },
        child: const Text("Add"),
      ),
    ],
  );

  SimpleDialog _editDialog(int id) => SimpleDialog(
    title: const Text("Update Task"),
    contentPadding: const EdgeInsets.all(20),
    children: [
      Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          validator: (v) =>
              v == null || v.isEmpty ? "Task cannot be empty" : null,
        ),
      ),
      const SizedBox(height: 20),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _updateTask(id);
            _snack("Task Updated");
          }
        },
        child: const Text("Update"),
      ),
    ],
  );

  SimpleDialog _deleteDialog(int id) => SimpleDialog(
    title: const Text("Delete Task?"),
    contentPadding: const EdgeInsets.all(20),
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              _deleteTask(id);
              _snack("Task Deleted");
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    ],
  );
}
