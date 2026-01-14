import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> todayTasks = [];
  bool isLoading = false;
  String? errorMessage;

  String get todayDate => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> loadTodayTasks() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      todayTasks = await ApiService.getTasksByDate(todayDate);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTask(Task task) async {
    errorMessage = null;

    try {
      final res = await ApiService.createTask(task);

      if (res['success'] == true) {
        final insertedId = res['id'];

        // Schedule notification if needed
        if (task.hasReminder && task.reminderTime != null) {
          await NotificationService.scheduleTaskReminder(
            insertedId,
            task.title,
            task.description,
            task.date,
            task.reminderTime!,
          );
        }

        await loadTodayTasks();
        return true;
      } else {
        errorMessage = res['message'] ?? 'Failed to add task';
        notifyListeners();
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(Task task) async {
    errorMessage = null;

    try {
      final res = await ApiService.updateTask(task);

      if (res['success'] == true) {
        // Cancel old notification and schedule new if reminder exists
        if (task.id != null) {
          await NotificationService.cancel(task.id!);

          if (task.hasReminder && task.reminderTime != null) {
            await NotificationService.scheduleTaskReminder(
              task.id!,
              task.title,
              task.description,
              task.date,
              task.reminderTime!,
            );
          }
        }

        await loadTodayTasks();
        return true;
      } else {
        errorMessage = res['message'] ?? 'Failed to update task';
        notifyListeners();
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteTask(int id) async {
    errorMessage = null;

    try {
      final res = await ApiService.deleteTask(id);

      if (res['success'] == true) {
        await NotificationService.cancel(id);
        await loadTodayTasks();
      } else {
        errorMessage = res['message'] ?? 'Failed to delete task';
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> toggleCompletion(int id, bool isCompleted) async {
    errorMessage = null;

    try {
      final res = await ApiService.toggleCompletion(id, isCompleted);

      if (res['success'] == true) {
        await loadTodayTasks();
      } else {
        errorMessage = res['message'] ?? 'Failed to update status';
        notifyListeners();
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }
}
