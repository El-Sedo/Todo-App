import 'package:flutter/material.dart';
import 'package:main_todo/models/todo_model.dart';
import 'package:main_todo/provider/todo_provider.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final todoProvider = context
        .watch<TodoProvider>(); //tells flutter to watch the named provider
    final todos = todoProvider
        .todos; //grabs the todos from the getter we put in todo_provider

    return Padding(
      padding: const EdgeInsets.only(top: 15.0, left: 13, right: 10),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Good Morning, S.E.D.O.😎",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 15),
            if (todos.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.assignment_turned_in_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      Text(
                        "No Existing Tasks",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      Text("Tap the '+' button to add one"),
                    ],
                  ),
                ),
              )
            else ...[
              Text(
                'You have ${todos.where((t) => !t.isDone).length} undone tasks',
              ),
              SizedBox(height: 15),
              Expanded(
                child: ListView.separated(
                  itemCount: todos.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final todo =
                        todos[index]; //this just creates a new "todo" from increasing values of index from thhe itembuilder, of the todos[index]
                    return Opacity(
                      opacity: todo.isDone ? 0.5 : 1,
                      child: ListTile(
                        onLongPress: () {
                          showModalBottomSheet(
                            context: context,
                            builder: (context) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: Icon(Icons.edit, color: Colors.blue),
                                  title: const Text("Edit Todo"),
                                  onTap: () {
                                    Navigator.pop(
                                      context,
                                    ); //which closes the menu
                                    showEditTodoSheet(
                                      context,
                                      todo,
                                    ); //calls the editing form
                                  },
                                ),
                                ListTile(
                                  leading: Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  title: const Text("Delete Todo"),
                                  onTap: () {
                                    Navigator.pop(context);
                                    confirmDelete(context, todo);
                                  },
                                ),
                                SizedBox(height: 25),
                              ],
                            ),
                          );
                        },
                        leading: Checkbox(
                          value: todo.isDone,
                          onChanged: (_) {
                            context.read<TodoProvider>().toggleTodoStatus(todo);
                          },
                        ),
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        subtitle: Text(
                          todo.description,
                          style: TextStyle(
                            fontSize: 13,
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        trailing: Icon(Icons.flag, color: todo.priority.color),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => SizedBox(height: 2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
