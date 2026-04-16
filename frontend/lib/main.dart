import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => TodoPageState();
}

class TodoPageState extends State<TodoPage> {
  List tasks = [];
  final TextEditingController controller = TextEditingController();

  final String baseUrl = "http://localhost:3000/tasks";

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }


  Future<void> fetchTasks() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      setState(() {
        tasks = jsonDecode(res.body);
      });
    } catch (e) {
      debugPrint("Error fetching tasks: $e");
    }
  }

  
  Future<void> addTask(String title) async {
    if (title.isEmpty) return;

    await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title}),
    );

    controller.clear();
    fetchTasks();
  }

  // delete task
  Future<void> deleteTask(String id) async {
    await http.delete(Uri.parse("$baseUrl/$id"));
    fetchTasks();
  }

  // update task
  Future<void> updateTask(String id, String newTitle) async {
    await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": newTitle}),
    );

    fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),

      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        title: const Text(
          "TMapp",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      //bod with dotted bg
      body: Stack(
        children: [

          // dotted bg
          const Positioned.fill(
            child: DottedBackground(),
          ),

          // main content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                // input + add
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Add new task...",
                          hintStyle:
                              const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: const Color(0xFF1F2933),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => addTask(controller.text),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // list
                Expanded(
                  child: ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F2933),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                tasks[index]['title'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ),

                            // edit
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.orange),
                              onPressed: () {
                                TextEditingController editController =
                                    TextEditingController(
                                        text: tasks[index]['title']);

                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor:
                                        const Color(0xFF1F2933),
                                    title: const Text(
                                      "Update Task",
                                      style: TextStyle(
                                          color: Colors.white),
                                    ),
                                    content: TextField(
                                      controller: editController,
                                      style: const TextStyle(
                                          color: Colors.white),
                                      decoration: const InputDecoration(
                                        hintText: "New task name",
                                        hintStyle: TextStyle(
                                            color: Colors.white54),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: const Text(
                                          "Cancel",
                                          style: TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              Colors.orange,
                                        ),
                                        onPressed: () {
                                          updateTask(
                                            tasks[index]['_id'],
                                            editController.text,
                                          );
                                          Navigator.pop(context);
                                        },
                                        child:
                                            const Text("Update"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            // delete
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.redAccent),
                              onPressed: () =>
                                  deleteTask(tasks[index]['_id']),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // float btn
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () => addTask(controller.text),
        child: const Icon(Icons.add),
      ),
    );
  }
}

//dotted bg widget


class DottedBackground extends StatelessWidget {
  const DottedBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DotPainter(),
      size: Size.infinite,
    );
  }
}

class DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.fill;

    const double spacing = 22;
    const double radius = 1.2;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// thank you for joining this session follow us ishconnect on all social medias