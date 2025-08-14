import 'package:get/get.dart';
import 'services/api_service.dart';
import 'controllers/projects_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiService>(() => ApiService());
    Get.lazyPut<ProjectsController>(
      () => ProjectsController(apiService: Get.find()),
    );
  }
}
