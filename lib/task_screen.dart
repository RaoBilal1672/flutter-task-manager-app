import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  TextEditingController taskController =
  TextEditingController();

  List<String> tasks = [];
  List<bool> completedTasks = [];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void loadTasks() async {
    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    setState(() {
      tasks = prefs.getStringList('tasks') ?? [];

      completedTasks = prefs
          .getStringList('completed')
          ?.map((e) => e == 'true')
          .toList() ??
          [];
    });
  }

  void saveTasks() async {
    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    prefs.setStringList('tasks', tasks);

    prefs.setStringList(
      'completed',
      completedTasks.map((e) => e.toString()).toList(),
    );
  }

  void addTask() {
    if (taskController.text.isNotEmpty) {
      setState(() {
        tasks.add(taskController.text);

        completedTasks.add(false);
      });

      saveTasks();

      taskController.clear();
    }
  }

  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);

      completedTasks.removeAt(index);
    });

    saveTasks();
  }

  void toggleTask(int index) {
    setState(() {
      completedTasks[index] =
      !completedTasks[index];
    });

    saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Manager"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: taskController,

                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                    ),

                    decoration: const InputDecoration(
                      hintText: "Enter Task",
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                ElevatedButton(
                  onPressed: addTask,
                  child: const Text("Add"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,

                itemBuilder: (context, index) {
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(15),
                    ),

                    child: ListTile(
                      leading: Checkbox(
                        value: completedTasks[index],

                        onChanged: (value) {
                          toggleTask(index);
                        },
                      ),

                      title: Text(
                        tasks[index],

                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 18,

                          decoration:
                          completedTasks[index]
                              ? TextDecoration
                              .lineThrough
                              : TextDecoration.none,
                        ),
                      ),

                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),

                        onPressed: () {
                          deleteTask(index);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}