class CategoryDetail {
  final String id;
  final String name;
  final String description;

  CategoryDetail({
    required this.id,
    required this.name,
    required this.description,
  });

  factory CategoryDetail.fromJson(Map<String, dynamic> json) {
    return CategoryDetail(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}