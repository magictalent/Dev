class BlogPost {
  final int id;
  final String title;
  final String author;
  final DateTime date;
  final int views;
  final String mainImage;
  final String detailedImage1;
  final String detailedImage2;
  final String newsText;
  final String overlayText;
  final String detailText;

  BlogPost({
    required this.id,
    required this.title,
    required this.author,
    required this.date,
    required this.views,
    required this.mainImage,
    required this.detailedImage1,
    required this.detailedImage2,
    required this.newsText,
    required this.overlayText,
    required this.detailText,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    return BlogPost(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      date:
          json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      views: json['views'] ?? 0,
      mainImage: json['mainImage'] ?? '',
      detailedImage1: json['detailedImage1'] ?? '',
      detailedImage2: json['detailedImage2'] ?? '',
      newsText: json['newsText'] ?? '',
      overlayText: json['overlayText'] ?? '',
      detailText: json['detailText'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'date': date.toIso8601String(),
      'views': views,
      'mainImage': mainImage,
      'detailedImage1': detailedImage1,
      'detailedImage2': detailedImage2,
      'newsText': newsText,
      'overlayText': overlayText,
      'detailText': detailText,
    };
  }
}
