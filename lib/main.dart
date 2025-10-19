import 'package:flutter/material.dart';
import 'storage.dart';

void main() {
  runApp(const TaskApp());
}

class TaskApp extends StatefulWidget {
  const TaskApp({super.key});

  @override
  State<TaskApp> createState() => _TaskAppState();
}

class _TaskAppState extends State<TaskApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'task manager',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: TaskListScreen(
        toggleTheme: () {
          setState(() {
            dark = !dark;
          });
        },
        dark: dark,
      ),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool dark;

  const TaskListScreen({
    super.key,
    required this.toggleTheme,
    required this.dark,
  });

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> tasks = [];
  final storage = TaskStorage();

  @override
  void initState() {
    super.initState();
    storage.loadTasks().then((saved) {
      setState(() {
        tasks = saved;
      });
    });
  }

  void _addTask(String name) {
    if (name.trim().isEmpty) return;
    setState(() {
      tasks.add({'name': name, 'done': false});
      _controller.clear();
    });
    storage.saveTasks(tasks);
  }

  void _toggleDone(int index) {
    setState(() {
      tasks[index]['done'] = !tasks[index]['done'];
    });
    storage.saveTasks(tasks);
  }

  void _deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
    storage.saveTasks(tasks);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('task manager'),
        actions: [
          Switch(
            value: widget.dark,
            onChanged: (_) => widget.toggleTheme(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration:
                        const InputDecoration(labelText: 'enter new task'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _addTask(_controller.text),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return ListTile(
                    title: Text(
                      task['name'],
                      style: TextStyle(
                        decoration: task['done']
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    leading: Checkbox(
                      value: task['done'],
                      onChanged: (_) => _toggleDone(index),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteTask(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
