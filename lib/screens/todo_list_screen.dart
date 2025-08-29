// lib/screens/todo_list_screen.dart
import 'package:flutter/material.dart';
import '../models/task.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<Task> _tasks = [];
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController(); // Controller for category

  // Helper method to group tasks by category
  Map<String, List<Task>> _getGroupedTasks() {
    final Map<String, List<Task>> groupedTasks = {};
    for (final task in _tasks) {
      // If the category doesn't exist in the map, create it
      (groupedTasks[task.category] ??= []).add(task);
    }
    return groupedTasks;
  }

  void _showTaskDialog({Task? existingTask}) {
    // If we are editing, pre-fill the text fields
    if (existingTask != null) {
      _taskController.text = existingTask.title;
      _categoryController.text = existingTask.category;
    } else {
      _taskController.clear();
      _categoryController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingTask == null ? 'Add Task' : 'Edit Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Task Title'),
              ),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(
                    labelText: 'Category', hintText: 'e.g., Work, Personal'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_taskController.text.isNotEmpty) {
                  setState(() {
                    String category = _categoryController.text.isEmpty
                        ? 'General'
                        : _categoryController.text;

                    if (existingTask == null) {
                      // Add new task
                      _tasks.add(Task(
                        title: _taskController.text,
                        category: category,
                      ));
                    } else {
                      // Edit existing task
                      existingTask.title = _taskController.text;
                      existingTask.category = category;
                    }
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupedTasks = _getGroupedTasks();
    final categories = groupedTasks.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter To-Do List'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _tasks.isEmpty
          ? const Center(
              child: Text("No tasks yet. Add one!"),
            )
          : ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final tasksInCategory = groupedTasks[category]!;
                return ExpansionTile(
                  title: Text(
                    category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  initiallyExpanded: true, // Keep groups expanded by default
                  children: tasksInCategory.map((task) {
                    return ListTile(
                      leading: Checkbox(
                        value: task.isDone,
                        onChanged: (value) {
                          setState(() {
                            task.isDone = value!;
                          });
                        },
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showTaskDialog(existingTask: task),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _tasks.remove(task);
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
    );
  }
}