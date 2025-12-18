import 'audio_segment_model.dart';

// sentinel to allow explicit nulls in copyWith
const _noChange = Object();

class AudioLabelingModel {
  final String? filePath;
  final String fileName;
  final double? tempOnset;
  final List<AudioSegment> segments;

  final Duration duration;
  final Duration position;
  final bool isPlaying;
  final bool isWaveformLoading;
  final bool isPicking; // 새로 추가된 필드: 파일 선택 중 상태
  final bool isUploading;

  const AudioLabelingModel({
    this.filePath,
    this.fileName = '파일 없음',
    this.tempOnset,
    this.segments = const [],
    this.duration = Duration.zero,
    this.position = Duration.zero,
    this.isPlaying = false,
    this.isWaveformLoading = false,
    this.isPicking = false,
    this.isUploading = false,
  });

  AudioLabelingModel copyWith({
    String? filePath,
    String? fileName,
    Object? tempOnset = _noChange, // use sentinel to allow explicit null
    List<AudioSegment>? segments,
    Duration? duration,
    Duration? position,
    bool? isPlaying,
    bool? isWaveformLoading,
    bool? isPicking,
    bool? isUploading,
  }) {
    return AudioLabelingModel(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      tempOnset: tempOnset == _noChange ? this.tempOnset : tempOnset as double?,
      segments: segments ?? this.segments,
      duration: duration ?? this.duration,
      position: position ?? this.position,
      isPlaying: isPlaying ?? this.isPlaying,
      isWaveformLoading: isWaveformLoading ?? this.isWaveformLoading,
      isPicking: isPicking ?? this.isPicking,
      isUploading: isUploading ?? this.isUploading,
    );
  }

  String getTempOnsetFormatted() {
    if (tempOnset == null) return 'N/A';
    final totalSeconds = tempOnset!;
    final hours = totalSeconds ~/ 3600;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toStringAsFixed(2).padLeft(5, '0');
    return '$hours:$minutes:$seconds';
  }
}
