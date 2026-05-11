class StoryModel {
  final int id;
  final String title;
  final String by;
  final int score;
  final List<dynamic>? kids;
  final String? url;
  final String? text;
  final int? descendants;
  final int? time;

  StoryModel({
    required this.id,
    required this.title,
    required this.by,
    required this.score,
    this.kids,
    this.url,
    this.text,
    this.descendants,
    this.time,
  });

  factory StoryModel.fromJson(
      Map<String, dynamic> json) {

    return StoryModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? "",
      by: json['by'] ?? "",
      score: json['score'] ?? 0,
      kids: json['kids'] ?? [],
      url: json['url'],
      text: json['text'],
      descendants: json['descendants'] ?? 0,
      time: json['time'],
    );
  }
}