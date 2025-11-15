// lib/widgets/task_tile.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tarefa_diaria/models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final Function(bool?) onStatusChanged;
  final VoidCallback onDelete;
  final VoidCallback onEdit; // NOVO PARÂMETRO para a função de editar

  const TaskTile({
    super.key,
    required this.task,
    required this.onStatusChanged,
    required this.onDelete,
    required this.onEdit, // Adicionado ao construtor
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        title: Text(
          task.title,
          style: GoogleFonts.poppins(
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? Colors.grey : Colors.black87,
            fontWeight: task.isDone ? FontWeight.normal : FontWeight.w500,
          ),
        ),
        subtitle: Text(
          // Mantive o formato que exibe a data completa para clareza
          '${DateFormat.MMMEd('pt_BR').format(task.date)} às ${DateFormat.Hm('pt_BR').format(task.date)}h',
          style: GoogleFonts.poppins(),
        ),
        leading: Checkbox(
          value: task.isDone,
          onChanged: onStatusChanged,
          activeColor: const Color(0xff2575fc),
        ),
        // MUDANÇA PRINCIPAL AQUI
        // Trocamos um único IconButton por uma Row com dois botões.
        trailing: Row(
          mainAxisSize: MainAxisSize.min, // Faz a Row ocupar o mínimo de espaço
          children: [
            // Botão de Editar
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
              tooltip: 'Editar Tarefa', // Texto que aparece ao segurar o botão
              onPressed: onEdit,
            ),
            // Botão de Deletar
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Excluir Tarefa',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
