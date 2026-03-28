class AdModel {
  final int id;
  final String title;
  final String? description;
  final String imageUrl;
  final String? linkUrl;
  final String adType;

  AdModel({
    required this.id,
    required this.title,
    this.description,
    required this.imageUrl,
    this.linkUrl,
    required this.adType,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) {
    return AdModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String,
      linkUrl: json['linkUrl'] as String?,
      adType: json['adType'] as String,
    );
  }
}
