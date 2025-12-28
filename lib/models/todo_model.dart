import 'package:flutter/material.dart';
import 'package:main_todo/provider/todo_provider.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 1)
enum Priority {
  @HiveField(0)
  urgent(color: Colors.red, title: 'Urgent'),
  @HiveField(1)
  high(color: Colors.orange, title: 'High'),
  @HiveField(2)
  medium(color: Colors.amber, title: 'Medium'),
  @HiveField(3)
  low(color: Colors.green, title: 'Low');

  const Priority({required this.color, required this.title});

  final Color color;
  final String title;
}

@HiveType(typeId: 0)
class Todo extends HiveObject {
  // this allows us to use '.save()' and '.delete()'
  @HiveField(0)
  final String title;
  @HiveField(1)
  final String description;
  @HiveField(2)
  Priority priority;
  @HiveField(3)
  bool isDone;

  Todo({
    required this.title,
    required this.description,
    required this.priority,
    required this.isDone,
  });

  Todo copyWith({
    String? title,
    String? description,
    Priority? priority,
    bool? isDone,
  }) {
    return Todo(
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
    );
  }

  // this allows me to change the state of isDone without affecting the rest of the fields in the class item
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
} // this is a logic for the capitalize function to be used in different places in the app, capitalizing first letter first then

// adding logic for adding a todo
void showAddTodoSheet(BuildContext context) {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  Priority selectedPriority = Priority.medium;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize
                  .min, //this restricts the size of the sheets to its content
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Task',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "What needs to be done?",
                  ),
                  autofocus: true,
                ),
                TextField(
                  controller: descController,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: "Describe the task",
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 20),
                const Text("Priority: "),
                Row(
                  children: Priority.values
                      .map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(p.title),
                            selected: selectedPriority == p,
                            onSelected: (bool selected) {
                              setSheetState(() => selectedPriority = p);
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isNotEmpty) {
                        final newTodo = Todo(
                          title: titleController.text,
                          description: descController.text,
                          priority: selectedPriority,
                          isDone: false,
                        );
                        context.read<TodoProvider>().addTodo(newTodo);
                        Navigator.pop(context);
                      }
                    },
                    child: Text('Save Task'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );
    },
  );
}

// logic for editing todo
void showEditTodoSheet(BuildContext context, Todo todo) {
  final titleController = TextEditingController(text: todo.title);
  final descController = TextEditingController(text: todo.description);
  Priority selectedPriority = todo.priority;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheetState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Edit Task",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: descController,
              maxLines: null,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 10),
            Row(
              children: Priority.values
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(p.title),
                        selected: selectedPriority == p,
                        onSelected: (bool selected) {
                          setSheetState(() => selectedPriority = p);
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
            ElevatedButton(
              onPressed: () {
                // Create the updated version using copyWith
                final updatedTodo = todo.copyWith(
                  title: titleController.text,
                  description: descController.text,
                  priority: selectedPriority,
                );

                context.read<TodoProvider>().updateTodo(todo, updatedTodo);
                Navigator.pop(context);
              },
              child: const Text("Update Task"),
            ),
            SizedBox(height: 25),
          ],
        ),
      ),
    ),
  );
}

//deletion confirmation logic
Future<void> confirmDelete(BuildContext context, Todo todo) async {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Delete Task"),
        content: Text("Are you sure you want to delete '${todo.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              // call the deleting logic from provider file
              context.read<TodoProvider>().delTodo(todo);
              //close the dialogue
              Navigator.pop(context);
              // show a snackbar confirmation
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Todo Deleted")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
}
