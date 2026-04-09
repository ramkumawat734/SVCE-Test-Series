class Topic {
  final String id;
  final String name;
  final String description;
  final int questions;

  Topic({
    required this.id,
    required this.name,
    required this.description,
    required this.questions,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      questions: json['questions'] is int ? json['questions'] : 0,
    );
  }
}