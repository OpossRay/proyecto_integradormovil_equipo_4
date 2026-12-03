class Task {
  final String id;
  final String title;
  final bool completed;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    this.completed = false,
  });

  Task copyWith({
    String? title,
    bool? completed,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'completed': completed,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      completed: json['completed'] as bool,
      createdAt: DateTime.parse(
        json['createdAt'] as String,
      ),
    );
  }
}
