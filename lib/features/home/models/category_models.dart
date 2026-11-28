class Category {
  final String id;
  final String name;
  final String imageUrl;

  Category({required this.name, required this.imageUrl, required this.id});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      imageUrl: json['imageUrl'],
    );
  }

  /// Cria a partir de um documento do Firestore, onde o [id] vem separado
  /// do corpo do documento ([data]).
  factory Category.fromMap(String id, Map<String, dynamic> data) {
    return Category(
      id: id,
      name: data['name'] as String,
      imageUrl: data['imageUrl'] as String,
    );
  }

  /// Corpo do documento gravado no Firestore (sem o id).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imageUrl': imageUrl,
    };
  }
}
