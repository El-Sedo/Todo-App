import 'package:flutter/material.dart';
import 'package:main_todo/models/todo_model.dart';
import 'package:main_todo/provider/todo_provider.dart';
import 'package:provider/provider.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final todoProvider = context.watch<TodoProvider>();
    final doneTodos = todoProvider.completeTodos;
    final undoneTodos = todoProvider.incompleteTodos;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    "TODOs:",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final unDoneTodo = undoneTodos[index];
                        return ListTile(
                          leading: Checkbox(
                            value: unDoneTodo.isDone,
                            onChanged: (_) {
                              context.read<TodoProvider>().toggleTodoStatus(
                                unDoneTodo,
                              );
                            },
                          ),
                          title: Text(
                            unDoneTodo.title[0].capitalize(),
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            unDoneTodo.description[0].toUpperCase() +
                                unDoneTodo.description.substring(1),
                            style: TextStyle(fontSize: 13),
                          ),
                          trailing: Icon(
                            Icons.flag,
                            color: unDoneTodo.priority.color,
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => SizedBox(height: 2),
                      itemCount: undoneTodos.length,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    "DONE:",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final doneTodo = doneTodos[index];
                        return ListTile(
                          leading: Checkbox(
                            value: doneTodo.isDone,
                            onChanged: (_) {
                              context.read<TodoProvider>().toggleTodoStatus(
                                doneTodo,
                              );
                            },
                          ),
                          title: Text(
                            doneTodo.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: doneTodo.isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: Text(
                            doneTodo.description
                                .capitalize(), //this uses the capitalize logic in models,
                            style: TextStyle(
                              fontSize: 13,
                              decoration: doneTodo.isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          trailing: Icon(
                            Icons.flag,
                            color: doneTodo.priority.color,
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => SizedBox(height: 2),
                      itemCount: doneTodos.length,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
