import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/projects_controller.dart';
import '../models/project.dart';

class ProjectListPage extends StatelessWidget {
  const ProjectListPage({super.key});

  Color _statusColor(String? status) {
    switch (status) {
      case 'active':
        return Colors.blue;
      case 'done':
        return Colors.green;
      case 'draft':
        return Colors.grey;
      default:
        return Colors.black54;
    }
  }

  IconData _statusIcon(String? status) {
    switch (status) {
      case 'active':
        return Icons.play_arrow;
      case 'done':
        return Icons.check_circle;
      case 'draft':
        return Icons.pending;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProjectsController ctrl = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ctrl.fetchProjects(refresh: true),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search projects...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onChanged: (value) {
                  // Debounce search to avoid too many API calls
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (value == ctrl.searchQuery.value) return;
                    ctrl.search(value);
                  });
                },
              ),
            ),
            Expanded(
              child: Obx(() {
                if (ctrl.isLoading.value && ctrl.projects.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (ctrl.error.isNotEmpty && ctrl.projects.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Error: ${ctrl.error.value}'),
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 600;
                    return RefreshIndicator(
                      onRefresh: () => ctrl.fetchProjects(refresh: true),
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
                              itemCount: ctrl.projects.length + 1,
                              itemBuilder: (context, index) {
                                // If we're at the end of the list
                                if (index == ctrl.projects.length) {
                                  if (ctrl.isLoading.value) {
                                    return const Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: Center(child: CircularProgressIndicator()),
                                    );
                                  }

                                  if (ctrl.hasMoreData.value) {
                                    // Load more data when reaching the end
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      ctrl.fetchProjects();
                                    });
                                    return const Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: Center(child: CircularProgressIndicator()),
                                    );
                                  }

                                  if (ctrl.projects.isEmpty) {
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(16.0),
                                        child: Text('No projects found'),
                                      ),
                                    );
                                  }

                                  return const SizedBox.shrink();
                                }

                                final Project p = ctrl.projects[index];

                                return Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 3,
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(8),
                                      leading: CircleAvatar(
                                        backgroundColor: _statusColor(p.status),
                                        radius: 24,
                                        child: Icon(
                                          _statusIcon(p.status),
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      title: Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (p.description != null &&
                                              p.description!.trim().isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 4, bottom: 4),
                                              child: Text(
                                                p.description!,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                          Row(
                                            children: [
                                              const Icon(Icons.flag, size: 14),
                                              const SizedBox(width: 4),
                                              Text(
                                                p.status ?? '—',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: _statusColor(p.status),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              const Icon(Icons.calendar_today, size: 14),
                                              const SizedBox(width: 4),
                                              Text(
                                                p.dueDate ?? '—',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      trailing: Wrap(
                                        spacing: 4,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit,
                                                color: Colors.blue),
                                            tooltip: 'Edit',
                                            onPressed: () =>
                                                Get.toNamed('/edit', arguments: p),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red),
                                            tooltip: 'Delete',
                                            onPressed: () async {
                                              final confirm = await Get.dialog<bool>(
                                                AlertDialog(
                                                  title: const Text('Delete Project'),
                                                  content: Text(
                                                    'Are you sure you want to delete "${p.name}"?',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Get.back(result: false),
                                                      child: const Text('Cancel'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () =>
                                                          Get.back(result: true),
                                                      child: const Text('Delete'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              if (confirm == true) {
                                                final success = await ctrl.removeProject(
                                                  p.id!,
                                                );
                                                if (success) {
                                                  Get.snackbar(
                                                    'Deleted',
                                                    'Project removed',
                                                    snackPosition: SnackPosition.BOTTOM,
                                                  );
                                                } else {
                                                  Get.snackbar(
                                                    'Error',
                                                    ctrl.error.value,
                                                    snackPosition: SnackPosition.BOTTOM,
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Pagination info
                          if (ctrl.projects.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                'Page ${ctrl.currentPage} of ${ctrl.lastPage}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/add'),
        tooltip: 'Add Project',
        icon: const Icon(Icons.add),
        label: const Text("Add"),
      ),
    );
  }
}
