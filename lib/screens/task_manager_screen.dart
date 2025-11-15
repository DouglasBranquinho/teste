// lib/screens/task_manager_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tarefa_diaria/models/task.dart';
import 'package:tarefa_diaria/screens/add_task_screen.dart';
import 'package:tarefa_diaria/screens/edit_task_screen.dart';
import 'package:tarefa_diaria/services/auth_service.dart';
import 'package:tarefa_diaria/services/firestore_service.dart';
import 'package:tarefa_diaria/widgets/task_tile.dart';

class TaskManagerScreen extends StatefulWidget {
  const TaskManagerScreen({super.key});

  @override
  State<TaskManagerScreen> createState() => _TaskManagerScreenState();
}

class _TaskManagerScreenState extends State<TaskManagerScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  // Função para construir o cabeçalho de data
  Widget _buildDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    String headerText;
    if (date == today) {
      headerText = 'Hoje';
    } else if (date == tomorrow) {
      headerText = 'Amanhã';
    } else {
      headerText = DateFormat.MMMMEEEEd('pt_BR').format(date);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        headerText,
        style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple),
      ),
    );
  }

  // Função auxiliar para construir as listas
  List<Widget> _buildTaskList(List<Task> tasks, String userId,
      {bool arePending = true}) {
    DateTime? lastHeaderDate;
    List<Widget> taskWidgets = [];

    for (var task in tasks) {
      final taskDate = DateTime(task.date.year, task.date.month, task.date.day);

      if (arePending) {
        bool showHeader = false;
        if (lastHeaderDate == null || !isSameDay(taskDate, lastHeaderDate)) {
          showHeader = true;
          lastHeaderDate = taskDate;
        }
        if (showHeader) {
          taskWidgets.add(_buildDateHeader(taskDate));
        }
      }

      taskWidgets.add(TaskTile(
        task: task,
        onStatusChanged: (value) {
          _firestoreService.updateTaskStatus(userId, task.id, value!);
        },
        onDelete: () {
          _firestoreService.deleteTask(userId, task.id);
        },
        onEdit: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => EditTaskScreen(task: task)),
          );
        },
      ));
    }
    return taskWidgets;
  }

  // Função para checar se dois DateTime são no mesmo dia
  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return false;
    }
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        // --- MUDANÇA 1: Remove a seta de voltar automática ---
        automaticallyImplyLeading: false,
        // --- MUDANÇA 2: Cor do título para branco ---
        title: Text('Minhas Tarefas',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white, // Define a cor do texto como branco
            )),
        backgroundColor: const Color(0xff6a11cb),
        actions: [
          // --- MUDANÇA 3: Cor do ícone de logout para branco ---
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _authService.signOut(),
          ),
        ],
      ),
      // --- MUDANÇA 4: Cor do ícone '+' para branco ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddTaskScreen()),
          );
        },
        backgroundColor:
            const Color(0xff6a11cb), // Botão no mesmo roxo da AppBar
        icon: const Icon(Icons.add, color: Colors.white), // Ícone branco
        label: Text("Nova Tarefa",
            style: GoogleFonts.poppins(
              color: Colors.white, // Texto branco
            )),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: StreamBuilder<User?>(
              stream: _authService.authStateChanges,
              builder: (context, snapshot) {
                final userName =
                    snapshot.data?.displayName?.trim().isEmpty ?? true
                        ? 'Usuário'
                        : snapshot.data!.displayName!;
                return Text(
                  'Olá, seja bem vindo $userName!',
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Task>>(
              stream: _firestoreService.getAllPendingAndRecentTasks(user!.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text('Nenhuma tarefa pendente!',
                        style: GoogleFonts.poppins(
                            fontSize: 18, color: Colors.grey)),
                  );
                }

                List<Task> tasks = snapshot.data!;
                final pendingTasks =
                    tasks.where((task) => !task.isDone).toList();
                final completedTasks =
                    tasks.where((task) => task.isDone).toList();

                return ListView(
                  padding: const EdgeInsets.only(top: 10, bottom: 80),
                  children: [
                    ..._buildTaskList(pendingTasks, user.uid),
                    if (completedTasks.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline,
                                color: Colors.green),
                            const SizedBox(width: 8),
                            Text(
                              'Concluídas',
                              style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                      ..._buildTaskList(completedTasks, user.uid,
                          arePending: false),
                    ]
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
