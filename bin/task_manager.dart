import 'dart:io';

import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/storage.dart';

const _storagePath = 'tasks.json';

Future<void> main(List<String> arguments) async {
  stdout.writeln('Welcome to Task Manager CLI!');
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage(_storagePath);

  await _loadTasks(manager, storage);

  var exitRequested = false;
  while (!exitRequested) {
    _printMenu();
    final choice = stdin.readLineSync()?.trim() ?? '';
    switch (choice) {
      case '1':
        _handleAddTask(manager);
        break;
      case '2':
        _handleEditTask(manager);
        break;
      case '3':
        _handleSearch(manager);
        break;
      case '4':
        _handleDeleteTask(manager);
        break;
      case '5':
        await _handleSave(manager, storage);
        break;
      case '6':
        await _handleLoad(manager, storage);
        break;
      case '7':
        await storage.simulateNetworkDelay();
        break;
      case '0':
        exitRequested = true;
        break;
      default:
        stdout.writeln('Unknown option: $choice');
    }
  }

  stdout.writeln('Goodbye!');
}

Future<void> _loadTasks(TaskManager manager, TaskStorage storage) async {
  stdout.writeln('\n--- Loading Tasks ---');
  final tasks = await storage.loadTasks();
  if (tasks.isEmpty) {
    stdout.writeln('No saved tasks found.');
  } else {
    manager.replaceAll(tasks);
    stdout.writeln('Loaded ${tasks.length} tasks.');
  }
}

void _printMenu() {
  stdout.writeln('\n+--------------------------------------+');
  stdout.writeln('|        Task Manager Command Hub      |');
  stdout.writeln('+--------------------------------------+');
  stdout.writeln('| 1 | Add task                         |');
  stdout.writeln('| 2 | Edit task                        |');
  stdout.writeln('| 3 | Search tasks by title            |');
  stdout.writeln('| 4 | Delete task                      |');
  stdout.writeln('| 5 | Save tasks (JSON)                |');
  stdout.writeln('| 6 | Load tasks (JSON)                |');
  stdout.writeln('| 7 | Simulate async delay             |');
  stdout.writeln('| 0 | Exit                             |');
  stdout.writeln('+--------------------------------------+');
  stdout.write('Select option: ');
}

void _handleAddTask(TaskManager manager) {
  stdout.writeln('\n--- Add Task ---');
  final providedId = _prompt('ID (leave empty to auto-generate)');
  final id = providedId.isEmpty
      ? DateTime.now().microsecondsSinceEpoch.toString()
      : providedId;
  final title = _prompt('Title');
  if (title.isEmpty) {
    stdout.writeln('Title is required.');
    return;
  }
  final description = _prompt('Description (optional)');
  final dueDate = _promptForDate('Due date (YYYY-MM-DD, optional)');

  final task = Task(
    id: id,
    title: title,
    description: description,
    dueDate: dueDate,
  );

  final added = manager.addTask(task);
  stdout.writeln(added ? 'Task added.' : 'Task ID already exists.');
  _listTasks(manager);
}

void _handleEditTask(TaskManager manager) {
  stdout.writeln('\n--- Edit Task ---');
  final id = _prompt('Enter task ID to edit');
  final task = manager.findTaskById(id);
  if (task == null) {
    stdout.writeln('Task not found.');
    return;
  }

  stdout.writeln('Current task: $task');
  final newTitle = _prompt('New title (leave blank to keep)');
  final newDescription = _prompt('New description (leave blank to keep)');
  final newDueDate = _promptForDate('New due date (leave blank to keep)');
  final statusInput = _prompt(
    'Mark as completed? (y/n/blank to skip)',
  ).toLowerCase();
  bool? isCompleted;
  if (statusInput == 'y') {
    isCompleted = true;
  } else if (statusInput == 'n') {
    isCompleted = false;
  }

  final updated = manager.updateTask(
    id,
    title: newTitle.isEmpty ? null : newTitle,
    description: newDescription.isEmpty ? null : newDescription,
    dueDate: newDueDate,
    isCompleted: isCompleted,
  );

  stdout.writeln(updated ? 'Task updated.' : 'Failed to update task.');
}

void _handleSearch(TaskManager manager) {
  stdout.writeln('\n--- Search Tasks ---');
  final query = _prompt('Search text');
  if (query.isEmpty) {
    stdout.writeln('Search text required.');
    return;
  }
  final results = manager.searchTasksByTitle(query);
  if (results.isEmpty) {
    stdout.writeln('No tasks matched "$query".');
  } else {
    stdout.writeln('Found ${results.length} task(s):');
    for (final task in results) {
      stdout.writeln(task);
    }
  }
}

void _handleDeleteTask(TaskManager manager) {
  stdout.writeln('\n--- Delete Task ---');
  final id = _prompt('Enter task ID to delete');
  final removed = manager.removeTask(id);
  stdout.writeln(removed ? 'Task removed.' : 'Task not found.');
}

Future<void> _handleSave(TaskManager manager, TaskStorage storage) async {
  stdout.writeln('\n--- Saving Tasks ---');
  await storage.saveTasks(manager.allTasks);
}

Future<void> _handleLoad(TaskManager manager, TaskStorage storage) async {
  stdout.writeln('\n--- Loading Tasks ---');
  final tasks = await storage.loadTasks();
  manager.replaceAll(tasks);
  stdout.writeln('Now managing ${manager.allTasks.length} task(s).');
}

void _listTasks(TaskManager manager) {
  stdout.writeln('\n--- Current Tasks ---');
  if (manager.allTasks.isEmpty) {
    stdout.writeln('No tasks available.');
    return;
  }
  for (final task in manager.allTasks) {
    stdout.writeln(task);
  }
}

String _prompt(String label) {
  stdout.write('$label: ');
  return stdin.readLineSync()?.trim() ?? '';
}

DateTime? _promptForDate(String label) {
  final input = _prompt(label);
  if (input.isEmpty) {
    return null;
  }
  try {
    return DateTime.parse(input);
  } catch (_) {
    stdout.writeln('Invalid date format, ignoring.');
    return null;
  }
}
