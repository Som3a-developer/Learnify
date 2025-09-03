class CoursesModel {
  int? courseId;
  String? createdAt;
  String? title;
  String? category;
  String? publisher;
  String? url;
  String? description;
  String? thumbnailUrl;
  int? points;

  CoursesModel({
    this.courseId,
    this.createdAt,
    this.title,
    this.category,
    this.publisher,
    this.url,
    this.description,
    this.thumbnailUrl,
    this.points,
  });

  CoursesModel.fromJson(Map<String, dynamic> json) {
    courseId = json['course_id'];
    createdAt = json['created_at'];
    title = json['title'];
    category = json['category'];
    publisher = json['publisher'];
    url = json['url'];
    description = json['description'];
    thumbnailUrl = json['thumbnail_url'];
    points = json['points'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['course_id'] = courseId;
    data['created_at'] = createdAt;
    data['title'] = title;
    data['category'] = category;
    data['publisher'] = publisher;
    data['url'] = url;
    data['description'] = description;
    data['thumbnail_url'] = thumbnailUrl;
    data['points'] = points;
    return data;
  }
}
