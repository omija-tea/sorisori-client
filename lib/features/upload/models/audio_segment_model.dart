class AudioSegment {
  final double start;
  final double end;

  AudioSegment({required this.start, required this.end});

  Map<String, dynamic> toJson() => {
    'onset': start,
    'offset': end,
  };

  String getStartFormatted() {
    final totalSeconds = start;
    final hours = totalSeconds ~/ 3600;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toStringAsFixed(2).padLeft(5, '0');
    return '$hours:$minutes:$seconds';
  }

  String getEndFormatted() {
    final totalSeconds = end;
    final hours = totalSeconds ~/ 3600;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toStringAsFixed(2).padLeft(5, '0');
    return '$hours:$minutes:$seconds';
  }
}
