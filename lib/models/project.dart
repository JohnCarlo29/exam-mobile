class Project {
  final int? id;
  final String name;
  final String? description;
  final String? status;
  final String? dueDate;

  Project({
    this.id,
    required this.name,
    this.description,
    this.status,
    this.dueDate,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      name: json['name'] ?? '',
      description: json['description'],
      status: json['status'],
      dueDate: json['due_date'] ?? json['dueDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'status': status,
      'due_date': dueDate,
    };
  }
}
