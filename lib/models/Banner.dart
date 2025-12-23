class HomeBanner {
  final int id;
  final String image;
  final String title;
  final String description;

  HomeBanner({
    required this.id,
    required this.image,
    required this.title,
    required this.description,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    return HomeBanner(
      id: json['id'],
      image: json['image'],
      title: json['title'],
      description: json['description'],
    );
  }
}
