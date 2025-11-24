import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:test/test.dart';

void main() {
  group('TaskManager', () {
    test('adds and searches tasks', () {
      final manager = TaskManager();
      final task = Task(id: '1', title: 'Buy milk');

      expect(manager.addTask(task), isTrue);
      final results = manager.searchTasksByTitle('buy');

      expect(results, hasLength(1));
      expect(results.first.title, 'Buy milk');
    });

    test('updates existing task', () {
      final manager = TaskManager();
      final task = Task(id: '1', title: 'Write draft');
      manager.addTask(task);

      final updated = manager.updateTask(
        '1',
        title: 'Write final draft',
        description: 'Update chapter 2',
        isCompleted: true,
      );

      expect(updated, isTrue);
      expect(task.title, 'Write final draft');
      expect(task.description, 'Update chapter 2');
      expect(task.isCompleted, isTrue);
    });

    test('removes task by id', () {
      final manager = TaskManager();
      manager.addTask(Task(id: '1', title: 'Temp task'));

      expect(manager.removeTask('1'), isTrue);
      expect(manager.findTaskById('1'), isNull);
    });
  });

  test('saves and loads tasks via storage', () async {
    final tempDir = await Directory.systemTemp.createTemp('task_manager_test');
    final filePath = p.join(tempDir.path, 'tasks.json');
    final storage = TaskStorage(filePath);
    final tasks = [
      Task(
        id: '1',
        title: 'Persist me',
        description: 'Ensure JSON works',
        dueDate: DateTime.utc(2030, 1, 1),
      ),
    ];

    expect(await storage.saveTasks(tasks), isTrue);
    final loaded = await storage.loadTasks();

    expect(loaded, hasLength(1));
    expect(loaded.first.title, 'Persist me');
    expect(loaded.first.description, 'Ensure JSON works');

    await tempDir.delete(recursive: true);
  });
}
