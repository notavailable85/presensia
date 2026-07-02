class BatchModel {
  final int id;
  final String? name; // Asumsi
  final String? description; // Asumsi

  BatchModel({
    required this.id,
    this.name,
    this.description,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      id: json['id'] ?? 0,
      name: json['name'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}
