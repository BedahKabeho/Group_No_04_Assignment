import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';  // Import Task from models folder

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List<Task> tasks = [];
  TextEditingController taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? tasksString = prefs.getString('tasks');
    
    if (tasksString != null) {
      List<dynamic> tasksJson = jsonDecode(tasksString);
      setState(() {
        tasks = tasksJson.map((json) => Task.fromJson(json)).toList();
      });
    } else {
      setState(() {
        tasks = [
          Task(taskId: 1, taskName: "Complete Flutter assignment", isCompleted: false),
          Task(taskId: 2, taskName: "Study for midterm exam", isCompleted: true),
          Task(taskId: 3, taskName: "Buy groceries", isCompleted: false),
          Task(taskId: 4, taskName: "Read Flutter documentation", isCompleted: false),
          Task(taskId: 5, taskName: "Practice Dart programming", isCompleted: true),
        ];
      });
      _saveTasks();
    }
  }

  Future<void> _saveTasks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> tasksJson = tasks.map((task) => task.toJson()).toList();
    await prefs.setString('tasks', jsonEncode(tasksJson));
  }

  void _addTask() {
    String taskName = taskController.text.trim();
    if (taskName.isEmpty) return;
    
    int newId = DateTime.now().millisecondsSinceEpoch;
    
    setState(() {
      tasks.add(Task(
        taskId: newId,
        taskName: taskName,
        isCompleted: false,
      ));
    });
    
    _saveTasks();
    taskController.clear();
  }

  void _toggleTask(int taskId) {
    setState(() {
      for (var task in tasks) {
        if (task.taskId == taskId) {
          task.isCompleted = !task.isCompleted;
          break;
        }
      }
    });
    _saveTasks();
  }

  void _deleteTask(int taskId) {
    setState(() {
      tasks.removeWhere((task) => task.taskId == taskId);
    });
    _saveTasks();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Task'),
          content: TextField(
            controller: taskController,
            decoration: const InputDecoration(
              hintText: 'Enter task name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                taskController.clear();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
              ),
              onPressed: () {
                _addTask();
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        elevation: 0,
       
      ),
      
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.amber[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Total', tasks.length.toString(), Icons.assignment, Colors.blue),
                _buildStatCard('Completed', tasks.where((task) => task.isCompleted).length.toString(), Icons.check_circle, Colors.green),
                _buildStatCard('Pending', tasks.where((task) => !task.isCompleted).length.toString(), Icons.pending, Colors.orange),
              ],
            ),
          ),
          
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No tasks yet', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        Text('Tap + to add a new task', style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            onChanged: (value) => _toggleTask(task.taskId),
                            activeColor: Colors.amber,
                          ),
                          title: Text(
                            task.taskName,
                            style: TextStyle(
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              color: task.isCompleted ? Colors.grey : Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteTask(task.taskId),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }
}