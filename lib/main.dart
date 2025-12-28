import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:main_todo/models/todo_model.dart';
import 'package:main_todo/pages/favourites.dart';
import 'package:main_todo/pages/home.dart';
import 'package:main_todo/provider/todo_provider.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //we initialize hive
  await Hive.initFlutter();

  //we're registering the adapters we generated in the model file
  Hive.registerAdapter(TodoAdapter());
  Hive.registerAdapter(PriorityAdapter());

  //open the hive box
  await Hive.openBox<Todo>('todo_box');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TodoProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(214, 231, 131, 246),
          ),
        ),
        home: PageBuilder(),
      ),
    );
  }
}

class PageBuilder extends StatefulWidget {
  const PageBuilder({super.key});

  @override
  State<PageBuilder> createState() => _PageBuilderState();
}

class _PageBuilderState extends State<PageBuilder> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = HomePage();
      case 1:
        page = FavouritesPage();
      default:
        throw UnimplementedError('There is no widget for $selectedIndex');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'My Todo App',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => showAddTodoSheet(context),
            child: const Icon(CupertinoIcons.add, size: 25, weight: 800),
          ),
          body: Row(
            children: [
              Expanded(child: Container(child: page)),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .primary, // Desired color for the left border
                      width: 1.0,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: NavigationRail(
                    destinations: [
                      NavigationRailDestination(
                        icon: Icon(Icons.home),
                        label: Text('Home'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.favorite),
                        label: Text('Favourites'),
                      ),
                    ],
                    selectedIndex: selectedIndex,
                    onDestinationSelected: (value) {
                      setState(() {
                        selectedIndex = value;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
