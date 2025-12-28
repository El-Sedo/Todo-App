import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:main_todo/models/todo_model.dart';

class TodoProvider extends ChangeNotifier {
  // references the open hive box in main.dart
  Box<Todo> get _todoBox => Hive.box<Todo>('todo_box');

  // getter to convert the box values to list
  List<Todo> get todos => _todoBox.values.toList();

  // add function
  void addTodo(Todo todo) {
    _todoBox.add(todo);
    notifyListeners();
  }

  //edit todo function
  void updateTodo(Todo oldTodo, Todo updatedTodo) {
    final index = _todoBox.values.toList().indexOf(oldTodo);
    if (index != -1) {
      _todoBox.putAt(index, updatedTodo);
      notifyListeners();
    }
  }

  //delete todo using hive
  void delTodo(Todo todo) {
    todo.delete();
    notifyListeners();
  }

  //we have now run into an issue where because of our filters, the index on the "master list" won't be the index on any current list, so to fix it, we go use another form of toggle function per se
  void toggleTodoStatus(Todo todo) {
    //toggling by object this time
    final index = _todoBox.values.toList().indexOf(todo);
    if (index != -1) {
      final updatedTodo = todo.copyWith(isDone: !todo.isDone);
      _todoBox.putAt(index, updatedTodo); //update at the specific index
      // _todos[index] = _todos[index].copyWith(isDone: !_todos[index].isDone);
      notifyListeners();
    }
  }

  //adding  filters to  pick todos that are undone or done
  List<Todo> get incompleteTodos =>
      todos.where((todo) => !todo.isDone).toList();
  List<Todo> get completeTodos => todos.where((todo) => todo.isDone).toList();
}
