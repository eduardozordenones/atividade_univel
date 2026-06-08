import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo SQLite',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TodoListPage(),
    );
  }
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  List<Map<String, dynamic>> _todos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshTodos();
  }

  Future<void> _refreshTodos() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.readAllTodos();
    setState(() {
      _todos = data;
      _isLoading = false;
    });
  }

  void _showForm(int? id) async {
    final textController = TextEditingController();
    bool isDone = false;

    if (id != null) {
      // Exemplo de uso da Listagem por ID solicitado
      final existingTodo = await DatabaseHelper.instance.readTodoById(id);
      if (existingTodo != null) {
        textController.text = existingTodo['title'];
        isDone = existingTodo['isDone'] == 1;
      }
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      elevation: 5,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          top: 15,
          left: 15,
          right: 15,
          bottom: MediaQuery.of(context).viewInsets.bottom + 120,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextField(
              controller: textController,
              decoration: const InputDecoration(hintText: 'Título da Tarefa'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                if (textController.text.isEmpty) return;

                if (id == null) {
                  await DatabaseHelper.instance.create(textController.text);
                } else {
                  await DatabaseHelper.instance.update(id, textController.text, isDone);
                }

                if (!mounted) return;
                Navigator.of(context).pop();
                _refreshTodos();
              },
              child: Text(id == null ? 'Criar' : 'Atualizar'),
            )
          ],
        ),
      ),
    );
  }

  void _deleteTodo(int id) async {
    await DatabaseHelper.instance.delete(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tarefa deletada com sucesso!')),
    );
    _refreshTodos();
  }


  void _toggleTodoStatus(Map<String, dynamic> todo) async {
    final id = todo['id'];
    final title = todo['title'];
    final currentStatus = todo['isDone'] == 1;

    await DatabaseHelper.instance.update(id, title, !currentStatus);
    _refreshTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tarefas (CRUD)'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _todos.isEmpty
              ? const Center(child: Text('Nenhuma tarefa encontrada.'))
              : ListView.builder(
                  itemCount: _todos.length,
                  itemBuilder: (context, index) {
                    final todo = _todos[index];
                    final isCompleted = todo['isDone'] == 1;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 15, top: 10),
                      child: ListTile(
                        leading: Checkbox(
                          value: isCompleted,
                          onChanged: (_) => _toggleTodoStatus(todo),
                        ),
                        title: Text(
                          todo['title'],
                          style: TextStyle(
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, Colors.blue),
                              onPressed: () => _showForm(todo['id']),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, Colors.red),
                              onPressed: () => _deleteTodo(todo['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}