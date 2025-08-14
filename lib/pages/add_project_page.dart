import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart'; // For formatting
import '../controllers/projects_controller.dart';

class AddProjectPage extends StatefulWidget {
  const AddProjectPage({super.key});

  @override
  State<AddProjectPage> createState() => _AddProjectPageState();
}

class _AddProjectPageState extends State<AddProjectPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _status = 'draft';
  DateTime? _dueDate;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProjectsController ctrl = Get.find();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Project')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Obx(() {
            return AbsorbPointer(
              absorbing: ctrl.isLoading.value,
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Project Name',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter project name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    // Status dropdown
                    DropdownButtonFormField<String>(
                      value: _status,
                      items: ['draft', 'active', 'done']
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.capitalizeFirst ?? status),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _status = val;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Status'),
                    ),
                    const SizedBox(height: 12),

                    // Due date picker
                    InkWell(
                      onTap: _pickDueDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Due Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          _dueDate != null
                              ? DateFormat('yyyy-MM-dd').format(_dueDate!)
                              : 'Tap to select date',
                          style: TextStyle(
                            color: _dueDate != null
                                ? Colors.black
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;

                          final success = await ctrl.addProject(
                            name: _nameCtrl.text.trim(),
                            description: _descCtrl.text.trim().isEmpty
                                ? null
                                : _descCtrl.text.trim(),
                            status: _status,
                            dueDate: _dueDate != null
                                ? DateFormat('yyyy-MM-dd').format(_dueDate!)
                                : null,
                          );

                          if (success) {
                            Get.back();
                            Get.snackbar(
                              'Success',
                              'Project created',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          } else {
                            Get.snackbar(
                              'Error',
                              ctrl.error.value,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        },
                        child: ctrl.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Create Project'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
