// filepath: lib/features/inference/models/query_item_model.dart

import '../../shared/audio_status.dart';
import '../../upload/models/audio_segment_model.dart';

class QueryAudioModel {
  final int id;
  final String audioName;
  final DateTime createdAt;
  final List<AudioSegment> annotations;
  final AudioStatus status;

  QueryAudioModel({
    required this.id,
    required this.audioName,
    required this.createdAt,
    required this.status,
    this.annotations = const [],
  });

  factory QueryAudioModel.fromJson(Map<String, dynamic> json) {
    return QueryAudioModel(
      id: json['id'],
      audioName: json['file_name'],
      createdAt: DateTime.parse(json['created_at']),
      status: audioStatusFrom(json['status']),
      annotations:
          (json['annotations'] as List<dynamic>?)
              ?.map(
                (e) => AudioSegment(
                  start: (e['onset'] as num).toDouble(),
                  end: (e['offset'] as num).toDouble(),
                ),
              )
              .toList() ??
          [],
    );
  }
}
