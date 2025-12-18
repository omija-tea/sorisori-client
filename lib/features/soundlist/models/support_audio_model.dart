import '../../upload/models/audio_segment_model.dart';

class SupportAudioModel {
  final int id;
  final String audioName;
  final DateTime createdAt;
  final List<AudioSegment> annotation;

  SupportAudioModel({
    required this.id,
    required this.audioName,
    required this.createdAt,
    required this.annotation,
  });

  factory SupportAudioModel.fromJson(Map<String, dynamic> json) {
    return SupportAudioModel(
      id: json['id'],
      audioName: json['file_name'],
      createdAt: DateTime.parse(json['created_at']),
      annotation: (json['annotation'] as List<dynamic>)
          .map(
            (e) => AudioSegment(
              start: (e['onset'] as num).toDouble(),
              end: (e['offset'] as num).toDouble(),
            ),
          )
          .toList(),
    );
  }
}
