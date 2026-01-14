import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();

  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();

  bool _hasReminder = false;
  TimeOfDay? _reminderTime;

  String _priority = "medium";
  String _category = "General";

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? _time,
    );
    if (picked != null) {
      setState(() {
        _reminderTime = picked;
        _hasReminder = true;
      });
    }
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Task title is required ❗"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_date);
    final timeStr = DateFormat.jm().format(
      DateTime(0, 0, 0, _time.hour, _time.minute),
    );

    final reminderStr = _hasReminder && _reminderTime != null
        ? DateFormat.jm().format(
            DateTime(0, 0, 0, _reminderTime!.hour, _reminderTime!.minute),
          )
        : null;

    final task = Task(
      title: _title.text.trim(),
      description: _desc.text.trim(),
      date: dateStr,
      time: timeStr,
      isCompleted: false,
      hasReminder: _hasReminder,
      reminderTime: reminderStr,
      priority: _priority,
      category: _category,
    );

    final provider = Provider.of<TaskProvider>(context, listen: false);
    final ok = await provider.addTask(task);

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _hasReminder && _reminderTime != null
                ? "Task saved ✅ Reminder set for ${_reminderTime!.format(context)}"
                : "Task saved successfully ✅",
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) Navigator.pop(context);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? "Failed to save task ❌"),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E1A),
      appBar: AppBar(
        title: const Text("Add Task"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: ListView(
            children: [
              _buildTextField(_title, "Task Title", Icons.title),
              const SizedBox(height: 14),
              _buildTextField(_desc, "Description", Icons.notes, maxLines: 4),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: _buildPickerButton(
                      icon: Icons.calendar_month_outlined,
                      label: DateFormat('MMM d, yyyy').format(_date),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildPickerButton(
                      icon: Icons.access_time_outlined,
                      label: _time.format(context),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              SwitchListTile(
                value: _hasReminder,
                onChanged: (v) {
                  setState(() {
                    _hasReminder = v;
                    if (!v) _reminderTime = null;
                  });
                },
                title: const Text(
                  "Enable Reminder",
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  _reminderTime == null
                      ? "No reminder selected"
                      : "Remind at ${_reminderTime!.format(context)}",
                  style: const TextStyle(color: Colors.white70),
                ),
                activeColor: Colors.white,
              ),

              if (_hasReminder)
                _buildPickerButton(
                  icon: Icons.notifications_active_outlined,
                  label: _reminderTime == null
                      ? "Pick reminder time"
                      : _reminderTime!.format(context),
                  onTap: _pickReminderTime,
                ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: _priority,
                dropdownColor: const Color(0xFF1B1B2A),
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration("Priority", Icons.flag_outlined),
                items: const [
                  DropdownMenuItem(value: 'low', child: Text("Low")),
                  DropdownMenuItem(value: 'medium', child: Text("Medium")),
                  DropdownMenuItem(value: 'high', child: Text("High")),
                ],
                onChanged: (v) => setState(() => _priority = v!),
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: _category,
                dropdownColor: const Color(0xFF1B1B2A),
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration(
                  "Category",
                  Icons.category_outlined,
                ),
                items: const [
                  DropdownMenuItem(value: "General", child: Text("General")),
                  DropdownMenuItem(value: "Work", child: Text("Work")),
                  DropdownMenuItem(value: "Study", child: Text("Study")),
                  DropdownMenuItem(value: "Personal", child: Text("Personal")),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),

              const SizedBox(height: 26),

              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    "Save Task",
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration(label, icon),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white70),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.08),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildPickerButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
