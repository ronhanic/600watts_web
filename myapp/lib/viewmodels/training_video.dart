class TrainingVideo {
  final String title;
  final String section;
  final String category;
  final String youtubeId;
  final String url;

  const TrainingVideo({
    required this.title,
    required this.section,
    required this.category,
    required this.youtubeId,
    required this.url,
  });

  String get thumbnailUrl =>
      'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg';
}