class Task {
  final int? id;
  final String title;
  final String description;
  final String date; // yyyy-MM-dd
  final String time; // formatted time
  final bool isCompleted;

  final bool hasReminder;
  final String? reminderTime;

  final String priority; // low/medium/high
  final String? category;

  final String? createdAt;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.isCompleted,
    required this.hasReminder,
    required this.reminderTime,
    required this.priority,
    required this.category,
    this.createdAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      isCompleted: (json['is_completed'].toString() == '1'),
      hasReminder: (json['has_reminder'].toString() == '1'),
      reminderTime: json['reminder_time'],
      priority: (json['priority'] ?? 'medium').toString().toLowerCase(),
      category: json['category'] ?? 'General',
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "date": date,
      "time": time,
      "is_completed": isCompleted ? 1 : 0,
      "has_reminder": hasReminder ? 1 : 0,
      "reminder_time": reminderTime,
      "priority": priority,
      "category": category,
      "created_at": createdAt,
    };
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? date,
    String? time,
    bool? isCompleted,
    bool? hasReminder,
    String? reminderTime,
    String? priority,
    String? category,
    String? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderTime: reminderTime ?? this.reminderTime,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
