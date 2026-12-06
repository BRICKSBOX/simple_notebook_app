class Note {
  final String title;
  final String content;

  Note({required this.title, required this.content});

  Map<String, String> toJson() {
    return {
      "title": title,
      "content": content
    };
  }

  static Note fromJson(Map<String, String> json) {
    return Note(title: json["title"]!, content: json["content"]!);
  }
}
