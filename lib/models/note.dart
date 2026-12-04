class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.imagePath,
  });

  final String id;
  final String title;
  final String content;
  final String? imagePath;

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      imagePath: json['imagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'imagePath': imagePath,
  };
}
