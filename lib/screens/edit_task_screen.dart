// lib/screens/edit_task_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tarefa_diaria/models/task.dart';
import 'package:tarefa_diaria/services/auth_service.dart';
// IMPORT CORRIGIDO: de 'package.' para 'package:'
import 'package:tarefa_diaria/services/firestore_service.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task; // Recebe a tarefa que será editada

  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  // Controllers e variáveis de estado para os dados da tarefa
  late final TextEditingController _titleController;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Preenche os campos com os dados da tarefa existente quando a tela inicia
    _titleController = TextEditingController(text: widget.task.title);
    _selectedDate = widget.task.date;
    _selectedTime = TimeOfDay.fromDateTime(widget.task.date);
  }

  // Função para abrir o seletor de data
  Future<void> _pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  // Função para abrir o seletor de hora
  Future<void> _pickTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  // Função para salvar as alterações da tarefa
  void _updateTask() {
    if (_titleController.text.isEmpty ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor, preencha todos os campos.'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSaving = true);

    // Combina a data e hora selecionadas em um único objeto DateTime
    final finalDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    // Cria um novo objeto Task com os dados atualizados
    final updatedTask = Task(
      id: widget.task.id, // Mantém o ID original da tarefa
      title: _titleController.text,
      date: finalDateTime,
      isDone: widget.task.isDone, // Mantém o status de 'concluída'
    );

    final userId = AuthService().currentUser!.uid;
    // Cria uma instância do FirestoreService e chama a função de editar
    FirestoreService().editTask(userId, updatedTask).then((_) {
      if (mounted) {
        Navigator.of(context).pop(); // Volta para a tela anterior após salvar
      }
    });
  }

  // Limpa o controller quando a tela é descartada para evitar vazamentos de memória
  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editar Tarefa', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xff6a11cb),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campo de texto para o título da tarefa
            TextField(
              controller: _titleController,
              // A propriedade keyboardType padrão (TextInputType.text) é a correta.
              // Não adicione nenhum inputFormatter para não restringir os caracteres.
              decoration: InputDecoration(
                labelText: 'Qual é a tarefa?',
                labelStyle: GoogleFonts.poppins(),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),

            // Seletor de Data
            Text('Selecione a data',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            InkWell(
              onTap:
                  _pickDate, // Agora a função _pickDate está sendo usada aqui
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDate == null
                          ? 'Nenhuma data selecionada'
                          : DateFormat('dd/MM/yyyy', 'pt_BR')
                              .format(_selectedDate!),
                      style: GoogleFonts.poppins(fontSize: 16),
                    ),
                    const Icon(Icons.calendar_today, color: Colors.deepPurple),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Seletor de Hora
            Text('Selecione a hora',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickTime, // E a função _pickTime está sendo usada aqui
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedTime == null
                          ? 'Nenhuma hora selecionada'
                          : _selectedTime!.format(context),
                      style: GoogleFonts.poppins(fontSize: 16),
                    ),
                    const Icon(Icons.access_time, color: Colors.deepPurple),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Botão Salvar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2575fc),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 3))
                    : Text('SALVAR ALTERAÇÕES',
                        style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
