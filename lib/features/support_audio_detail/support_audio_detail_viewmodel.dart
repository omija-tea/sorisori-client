import 'dart:async';
import 'dart:developer';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../soundlist/models/support_audio_model.dart';
import 'support_audio_detail_repository.dart';

class SupportAudioState {
  final SupportAudioModel? supportAudio;
  final bool isLoading;
  final String? error;
  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final bool isWaveformLoading;

  const SupportAudioState({
    this.supportAudio,
    this.isLoading = false,
    this.error,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isPlaying = false,
    this.isWaveformLoading = false,
  });

  SupportAudioState copyWith({
    SupportAudioModel? supportAudio,
    bool? isLoading,
    String? error,
    Duration? position,
    Duration? duration,
    bool? isPlaying,
    bool? isWaveformLoading,
  }) {
    return SupportAudioState(
      supportAudio: supportAudio ?? this.supportAudio,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      isWaveformLoading: isWaveformLoading ?? this.isWaveformLoading,
    );
  }
}

class SupportAudioNotifier extends Notifier<SupportAudioState> {
  SupportAudioNotifier(this.supportAudioId);

  final int supportAudioId;

  late final PlayerController _waveformController;

  StreamSubscription<int>? _positionSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  PlayerController get waveformController => _waveformController;

  @override
  SupportAudioState build() {
    _waveformController = PlayerController();

    _initAudioPlayerListeners();

    ref.onDispose(() {
      _positionSub?.cancel();
      _playerStateSub?.cancel();

      _waveformController.dispose();
    });

    // Load support audio
    Future.microtask(() => loadSupportAudio());

    return const SupportAudioState();
  }

  void _initAudioPlayerListeners() {
    // Listen to current duration changes (playback position)
    _positionSub = _waveformController.onCurrentDurationChanged.listen((ms) {
      // onCurrentDurationChanged emits milliseconds (int)
      state = state.copyWith(position: Duration(milliseconds: ms));
    });

    // Listen to player state changes
    _playerStateSub = _waveformController.onPlayerStateChanged.listen((
      playerState,
    ) {
      state = state.copyWith(
        isPlaying: playerState == PlayerState.playing,
      );
    });
  }

  Future<void> loadSupportAudio() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repository = ref.read(supportAudioRepositoryProvider);
      final supportAudio = await repository.fetchSupportAudio(supportAudioId);
      state = state.copyWith(supportAudio: supportAudio, isLoading: false);

      // Load audio file for playback
      await _loadAudioFile(supportAudioId);
    } catch (e) {
      log('Error loading support audio: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load support audio',
      );
    }
  }

  Future<void> _loadAudioFile(int supportAudioId) async {
    state = state.copyWith(isWaveformLoading: true);
    try {
      final repository = ref.read(supportAudioRepositoryProvider);

      // Download the audio file from server
      final filePath = await repository.downloadSupportAudioFile(
        supportAudioId,
      );

      // Prepare waveform player
      await _waveformController.preparePlayer(
        path: filePath,
        shouldExtractWaveform: true,
      );

      // Get duration after preparing
      final duration = await _waveformController.getDuration(DurationType.max);
      state = state.copyWith(
        duration: Duration(milliseconds: duration),
        isWaveformLoading: false,
      );

      log(
        'Support audio file loaded successfully: $filePath, duration: $duration ms',
      );
    } catch (e) {
      log('Error loading support audio file: $e');
      state = state.copyWith(
        isWaveformLoading: false,
        error: 'Failed to load audio file for playback',
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await _waveformController.pausePlayer();
    } else {
      await _waveformController.startPlayer();
    }
  }

  Future<void> seekTo(Duration position) async {
    await _waveformController.seekTo(position.inMilliseconds);
  }

  Future<void> seekBackward10() async {
    final newPos = state.position - const Duration(seconds: 10);
    await seekTo(newPos.isNegative ? Duration.zero : newPos);
  }

  Future<void> seekForward10() async {
    final newPos = state.position + const Duration(seconds: 10);
    await seekTo(newPos > state.duration ? state.duration : newPos);
  }

  String formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

final supportAudioNotifierProvider = NotifierProvider.autoDispose
    .family<SupportAudioNotifier, SupportAudioState, int>(
      SupportAudioNotifier.new,
    );
