import 'package:get/get.dart';
import '../models/project.dart';
import '../services/api_service.dart';

class ProjectsController extends GetxController {
  final ApiService apiService;
  ProjectsController({required this.apiService});

  // Reactive list of projects
  final RxList<Project> projects = <Project>[].obs;

  // Loading state
  final RxBool isLoading = false.obs;

  // Error message
  final RxString error = ''.obs;

  // Pagination states
  final RxInt currentPage = 1.obs;
  final RxInt lastPage = 1.obs;
  final RxBool hasMoreData = true.obs;

  // Search query
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProjects();
  }

  Future<void> fetchProjects({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      projects.clear();
      hasMoreData.value = true;
    }

    if (!hasMoreData.value && !refresh) return;

    try {
      isLoading.value = true;
      error.value = '';

      final result = await apiService.fetchProjects(
        page: currentPage.value,
        search: searchQuery.value,
      );

      if (refresh) {
        projects.clear();
      }

      projects.addAll(result.data);
      lastPage.value = result.lastPage;
      hasMoreData.value = result.nextPageUrl != null;

      if (hasMoreData.value) {
        currentPage.value++;
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) {
    searchQuery.value = query;
    fetchProjects(refresh: true);
  }

  Future<bool> addProject({
    required String name,
    String? description,
    String? status,
    String? dueDate,
  }) async {
    isLoading.value = true;
    error.value = '';
    try {
      final created = await apiService.createProject(
        name: name,
        description: description,
        status: status,
        dueDate: dueDate,
      );
      projects.insert(0, created);
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> editProject({
    required int id,
    required String name,
    String? description,
    String? status,
    String? dueDate,
  }) async {
    isLoading.value = true;
    error.value = '';
    try {
      final updated = await apiService.updateProject(
        id: id,
        name: name,
        description: description,
        status: status,
        dueDate: dueDate,
      );
      // Update in local list
      final idx = projects.indexWhere((p) => p.id == id);
      if (idx != -1) {
        projects[idx] = updated;
        projects.refresh();
      }
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> removeProject(int id) async {
    isLoading.value = true;
    error.value = '';
    try {
      await apiService.deleteProject(id);
      projects.removeWhere((p) => p.id == id);
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
