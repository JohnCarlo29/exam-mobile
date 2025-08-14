import 'package:exam/models/project.dart';

class PaginatedProjects {
  final List<Project> data;
  final int currentPage;
  final int lastPage;
  final String? nextPageUrl;

  PaginatedProjects({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
  });

  factory PaginatedProjects.fromJson(Map<String, dynamic> json) {
    return PaginatedProjects(
      data: (json['data'] as List)
          .map((e) => Project.fromJson(e))
          .toList(),
      currentPage: json['meta']['current_page'] ?? 1,
      lastPage: json['meta']['last_page'] ?? 1,
      nextPageUrl: json['links']['next'], // null if no next page
    );
  }
}
