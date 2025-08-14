import 'package:exam/pages/edit_project_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_bindings.dart';
import 'pages/project_list_page.dart';
import 'pages/add_project_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProjectsApp());
}

class ProjectsApp extends StatelessWidget {
  const ProjectsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Projects App',
      initialBinding: AppBindings(),
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const ProjectListPage()),
        GetPage(name: '/add', page: () => const AddProjectPage()),
        GetPage(name: '/edit', page: () => const EditProjectPage()),
      ],
    );
  }
}
