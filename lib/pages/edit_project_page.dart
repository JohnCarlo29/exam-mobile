import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/projects_controller.dart';
import '../models/project.dart';

class EditProjectPage extends StatefulWidget {
  const EditProjectPage({super.key});

  @override
  State<EditProjectPage> createState() => _EditProjectPageState();
}

class _EditProjectPageState extends State<EditProjectPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _status = 'draft';
  DateTime? _dueDate;
  late Project project;

  @override
  void initState() {
    super.initState();
    project = Get.arguments as Project;
    _nameCtrl.text = project.name;
    _descCtrl.text = project.description ?? '';
    _status = project.status ?? 'draft';
    if (project.dueDate != null && project.dueDate!.isNotEmpty) {
      _dueDate = DateTime.tryParse(project.dueDate!);
    }
  }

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
      firstDate: now.subtract(const Duration(days: 365)),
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
      appBar: AppBar(
        title: const Text('Edit Project'),
        centerTitle: true,
        elevation: 2,
      ),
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
                    // Project Name
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Project Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.work_outline),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter project name'
                          : null,
                    ),
                    const SizedBox(height: 12),

                    // Description
                    TextFormField(
                      controller: _descCtrl,
                      decoration: InputDecoration(
                        labelText: 'Description (optional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.description_outlined),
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
                      decoration: InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.flag_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Due date picker
                    InkWell(
                      onTap: _pickDueDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Due Date',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          prefixIcon: const Icon(Icons.calendar_today_outlined),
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

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: ctrl.isLoading.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          ctrl.isLoading.value ? 'Saving...' : 'Save Changes',
                          style: const TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: ctrl.isLoading.value
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;

                                final success = await ctrl.editProject(
                                  id: project.id!,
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
                                    'Updated',
                                    'Project updated successfully',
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
