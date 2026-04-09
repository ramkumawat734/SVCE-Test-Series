class Category {
  final String id;
  final String name;
  final String description;
  final int topics;
  final int questions;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.topics,
    required this.questions,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      topics: json['topics'] is int ? json['topics'] : 0,
      questions: json['questions'] is int ? json['questions'] : 0,
    );
  }
}