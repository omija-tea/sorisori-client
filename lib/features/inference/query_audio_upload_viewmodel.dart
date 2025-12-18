// filepath: lib/features/inference/inference_upload_viewmodel.dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'query_audio_repository.dart';

class InferenceUploadState {
  final bool isPicking;
  final bool isUploading;
  final String? fileName;
  final String? filePath;

  InferenceUploadState({
    this.isPicking = false,
    this.isUploading = false,
    this.fileName,
    this.filePath,
  });

  InferenceUploadState copyWith({
    bool? isPicking,
    bool? isUploading,
    String? fileName,
    String? filePath,
  }) {
    return InferenceUploadState(
      isPicking: isPicking ?? this.isPicking,
      isUploading: isUploading ?? this.isUploading,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
    );
  }
}

class InferenceUploadNotifier extends Notifier<InferenceUploadState> {
  late final QueryAudioRepository _repository = ref.read(
    queryAudioRepositoryProvider,
  );

  @override
  InferenceUploadState build() => InferenceUploadState();

  Future<void> pickFile() async {
    if (state.isPicking) return;
    state = state.copyWith(isPicking: true);
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['m4a', 'mp3', 'wav', 'aac', 'flac', 'ogg'],
      );
      if (result != null) {
        final path = result.files.single.path;
        final name = result.files.single.name;
        state = state.copyWith(filePath: path, fileName: name);
      }
    } on PlatformException catch (e) {
      // ignore
    } catch (e) {
      // ignore
    } finally {
      state = state.copyWith(isPicking: false);
    }
  }

  Future<String> pickAndUpload(int? supportAudioId) async {
    // combined helper: pick file and upload immediately
    await pickFile();
    if (state.filePath == null) return 'No file selected';
    return await upload(supportAudioId!);
  }

  Future<String> upload(int supportAudioId) async {
    if (state.filePath == null) return 'No file selected';
    state = state.copyWith(isUploading: true);
    try {
      final res = await _repository.uploadQueryAudio(
        supportAudioId,
        state.filePath!,
        state.fileName!,
      );
      return res;
    } catch (e) {
      return 'Upload failed: $e';
    } finally {
      state = state.copyWith(isUploading: false);
    }
  }
}

final inferenceUploadProvider =
    NotifierProvider.autoDispose<InferenceUploadNotifier, InferenceUploadState>(
      () => InferenceUploadNotifier(),
    );
