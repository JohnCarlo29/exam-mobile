import 'dart:convert';
import 'package:exam/models/paginated_project.dart';
import 'package:http/http.dart' as http;
import '../models/project.dart';

class ApiService {
  static const String baseUrl = 'http://localhost/api/v1';

  Future<PaginatedProjects> fetchProjects({int page = 1, String? search}) async {
    final queryParams = {
      'page': page.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final url = Uri.parse('$baseUrl/projects').replace(queryParameters: queryParams);
    final resp = await http.get(url, headers: {'Accept': 'application/json'});

    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      return PaginatedProjects.fromJson(data);
    } else {
      throw Exception('Failed to load projects (${resp.statusCode})');
    }
  }

  Future<Project> createProject({
    required String name,
    String? description,
    String? status,
    String? dueDate,
  }) async {
    final url = Uri.parse('$baseUrl/projects');
    final body = json.encode({
      'name': name,
      'description': description,
      'status': status,
      'due_date': dueDate,
    });

    final resp = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (resp.statusCode == 201 || resp.statusCode == 200) {
      final data = json.decode(resp.body);
      return Project.fromJson(data);
    } else {
      throw Exception(
        'Failed to create project (${resp.statusCode}): ${resp.body}',
      );
    }
  }

  Future<Project> updateProject({
    required int id,
    required String name,
    String? description,
    String? status,
    String? dueDate,
  }) async {
    final url = Uri.parse('$baseUrl/projects/$id');
    final body = json.encode({
      'name': name,
      'description': description,
      'status': status,
      'due_date': dueDate,
    });

    final resp = await http.put(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      return Project.fromJson(data);
    } else {
      throw Exception(
        'Failed to update project (${resp.statusCode}): ${resp.body}',
      );
    }
  }

  Future<void> deleteProject(int id) async {
    final url = Uri.parse('$baseUrl/projects/$id');
    final resp = await http.delete(
      url,
      headers: {'Accept': 'application/json'},
    );

    if (resp.statusCode != 204 && resp.statusCode != 200) {
      throw Exception(
        'Failed to delete project (${resp.statusCode}): ${resp.body}',
      );
    }
  }
}
