class BannerModel {
  final String id;
  final String imageUrl;
  final String? title;
  final String? description;
  final bool isActive;

  BannerModel({
    required this.id,
    required this.imageUrl,
    this.title,
    this.description,
    this.isActive = true,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['_id'] ?? json['id'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image'] ?? '',
      title: json['title'],
      description: json['description'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'title': title,
      'description': description,
      'isActive': isActive,
    };
  }
}
