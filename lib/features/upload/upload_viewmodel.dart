import 'dart:async';
import 'dart:convert';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart' as just_audio;

import '../support_audio_detail/support_audio_detail_repository.dart';
import 'models/audio_labeling_model.dart';
import 'models/audio_segment_model.dart';

class AudioLabelingNotifier extends Notifier<AudioLabelingModel> {
  late final just_audio.AudioPlayer _player;
  late final PlayerController _waveformController;

  // reentrancy guard to prevent concurrent FilePicker calls
  bool _isPickingInProgress = false;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<just_audio.PlayerState>? _playerStateSub;
  StreamSubscription<int>? _waveformPositionSub;
  StreamSubscription<void>? _waveformCompletionSub;

  @override
  AudioLabelingModel build() {
    _player = just_audio.AudioPlayer();
    _waveformController = PlayerController();

    state = const AudioLabelingModel();

    _initAudioPlayerListeners();

    ref.onDispose(() {
      _positionSub?.cancel();
      _durationSub?.cancel();
      _playerStateSub?.cancel();
      _waveformPositionSub?.cancel();
      _waveformCompletionSub?.cancel();

      _player.dispose();
      _waveformController.dispose();
    });

    return state;
  }

  void _initAudioPlayerListeners() {
    _positionSub = _player.positionStream.listen((p) {
      state = state.copyWith(position: p);
      // Sync waveform controller position with just_audio
      final currentWaveformPos = _waveformController.maxDuration;
      if (currentWaveformPos > 0) {
        final targetMs = p.inMilliseconds;
        // Only update if there's a significant difference to avoid constant updates
        _waveformController.seekTo(targetMs);
      }
    });

    _durationSub = _player.durationStream.listen((d) {
      state = state.copyWith(duration: d ?? Duration.zero);
    });

    _playerStateSub = _player.playerStateStream.listen((playerState) {
      if (playerState.playing != state.isPlaying) {
        state = state.copyWith(isPlaying: playerState.playing);
      }
    });

    _waveformCompletionSub = _waveformController.onCompletion.listen((_) {
      _player.pause();
      state = state.copyWith(isPlaying: false);
    });
  }

  PlayerController get waveformController => _waveformController;

  // 파일 선택
  Future<void> pickAudioFile() async {
    if (_isPickingInProgress) return;
    _isPickingInProgress = true;

    state = state.copyWith(isPicking: true);

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['m4a', 'mp3', 'wav', 'aac', 'flac', 'ogg'],
      );

      if (result != null) {
        String path = result.files.single.path!;
        final fileName = result.files.single.name;

        state = state.copyWith(
          filePath: path,
          fileName: fileName,
          segments: [],
          tempOnset: null,
          isWaveformLoading: true,
        );

        try {
          await _player.setFilePath(path);

          await _waveformController.preparePlayer(
            path: path,
            shouldExtractWaveform: true,
            noOfSamples: 100,
            volume: 1.0,
          );

          state = state.copyWith(isWaveformLoading: false);
        } catch (e) {
          // 로딩 실패
          print('Error loading audio: $e');
          state = state.copyWith(isWaveformLoading: false);
        }
      }
    } on PlatformException catch (e) {
      // FilePicker에서 발생하는 중복 요청 예외 등을 잡아냄
      print('[FilePicker] PlatformException: ${e.code} - ${e.message}');
    } catch (e) {
      print('[FilePicker] unexpected error: $e');
    } finally {
      // Clear both guards
      _isPickingInProgress = false;
      state = state.copyWith(isPicking: false);
    }
  }

  // 재생/일시정지 토글 (두 컨트롤러 동기화)
  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await _player.pause();
      state = state.copyWith(isPlaying: false);
    } else {
      await _player.play();
      state = state.copyWith(isPlaying: true);
    }
  }

  // 탐색 메서드: just_audio를 seek, 상태를 업데이트
  Future<void> seekTo(Duration position) async {
    try {
      await _player.seek(position);
      state = state.copyWith(position: position);
    } catch (e) {
      print('Error while seeking audio: $e');
    }
  }

  // 상대 탐색: 현재 위치에서 offset만큼 이동합니다 (offset은 음수/양수 가능).
  Future<void> seekBy(Duration offset) async {
    final current = state.position;
    final total = state.duration;

    // 만약 duration이 알려져 있지 않거나 0이면, 단순히 음수일 경우 0으로, 양수일 경우는 현재 위치로 유지
    if (total == Duration.zero) {
      final tentative = current + offset;
      final target = tentative < Duration.zero ? Duration.zero : tentative;
      await seekTo(target);
      return;
    }

    var target = current + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (target > total) target = total;

    await seekTo(target);
  }

  // 편의 메서드: 10초 뒤로/앞으로
  Future<void> seekBackward10() => seekBy(const Duration(seconds: -10));

  Future<void> seekForward10() => seekBy(const Duration(seconds: 10));

  // 마킹 로직
  String? markTimestamp() {
    final currentSeconds = state.position.inMilliseconds / 1000.0;

    if (state.tempOnset == null) {
      state = state.copyWith(tempOnset: currentSeconds);
    } else {
      final onset = state.tempOnset!;
      if (currentSeconds > onset) {
        final newSegments = List<AudioSegment>.from(state.segments)
          ..add(AudioSegment(start: onset, end: currentSeconds));
        state = state.copyWith(segments: newSegments, tempOnset: null);
      } else {
        return '끝점은 시작점보다 뒤에 있어야 합니다.';
      }
    }
    return null;
  }

  void removeSegment(int index) {
    final newSegments = List<AudioSegment>.from(state.segments)
      ..removeAt(index);
    state = state.copyWith(segments: newSegments);
  }

  Future<String> uploadToServer() async {
    if (state.filePath == null || state.segments.isEmpty) {
      return '전송할 데이터가 없습니다.';
    }

    try {
      state = state.copyWith(isUploading: true);

      final repository = ref.read(supportAudioRepositoryProvider);

      // Convert segments to the required format
      final labels = state.segments.map((segment) => segment.toJson()).toList();
      final labelsJson = jsonEncode({
        'labels': state.segments.map((segment) => segment.toJson()).toList(),
      });

      await repository.uploadSupportAudio(
        state.filePath!,
        state.fileName,
        labelsJson,
      );

      state = state.copyWith(isUploading: false);
      return '전송 완료';
    } catch (e) {
      state = state.copyWith(isUploading: false);
      print('Error uploading to server: $e');
      return '전송 중 오류 발생: $e';
    }
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
  }
}

final audioLabelingProvider =
    NotifierProvider.autoDispose<AudioLabelingNotifier, AudioLabelingModel>(
      () => AudioLabelingNotifier(),
    );
