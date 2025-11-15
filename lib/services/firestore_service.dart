// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tarefa_diaria/models/task.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Adicionar uma nova tarefa (continua o mesmo)
  Future<void> addTask(String userId, Task task) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .add(task.toMap());
  }

  // Função para ATUALIZAR O STATUS da tarefa (marcar como feita)
  Future<void> updateTaskStatus(String userId, String taskId, bool isDone) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(taskId)
        .update({'isDone': isDone});
  }

  // Função para EDITAR todos os dados de uma tarefa
  Future<void> editTask(String userId, Task task) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(task.id)
        .update(task.toMap());
  }

  // Deletar uma tarefa (continua o mesmo)
  Future<void> deleteTask(String userId, String taskId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  // Função para BUSCAR TODAS AS TAREFAS de hoje em diante
  Stream<List<Task>> getAllPendingAndRecentTasks(String userId) {
    DateTime now = DateTime.now();
    DateTime startOfToday = DateTime(now.year, now.month, now.day);

    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .orderBy('date')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList());
  }
}
