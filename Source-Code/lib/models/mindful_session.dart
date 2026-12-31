class MindfulSession {
  const MindfulSession({
    required this.artworkId,
    required this.date,
    required this.durationSeconds,
  });

  final String artworkId;
  final DateTime date;
  final int durationSeconds;

  Map<String, dynamic> toJson() => {
        'artworkId': artworkId,
        'date': date.toIso8601String(),
        'durationSeconds': durationSeconds,
      };

  static MindfulSession? fromJson(Map<String, dynamic> json) {
    final artworkId = json['artworkId'];
    final dateStr = json['date'];
    final duration = json['durationSeconds'];
    if (artworkId is! String || dateStr is! String || duration is! int) {
      return null;
    }
    final date = DateTime.tryParse(dateStr);
    if (date == null) return null;
    return MindfulSession(
      artworkId: artworkId,
      date: date,
      durationSeconds: duration,
    );
  }
}
