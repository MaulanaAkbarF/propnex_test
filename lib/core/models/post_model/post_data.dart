class PostData {
  final int id;
  final int userId;
  final String title;
  final String body;

  const PostData({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  PostData copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
  }) =>
      PostData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        body: body ?? this.body,
      );

  factory PostData.fromJson(Map<String, dynamic> json) => PostData(
    id: json['id'] as int? ?? 0,
    userId: json['userId'] as int? ?? 0,
    title: json['title']?.toString() ?? '',
    body: json['body']?.toString() ?? '',
  );
}
