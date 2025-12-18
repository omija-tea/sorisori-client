import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'upload_viewmodel.dart';

class UploadScreen extends ConsumerWidget {
  final int? supportAudioId;

  const UploadScreen({super.key, this.supportAudioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioLabeling = ref.watch(audioLabelingProvider);
    final audioLabelingNotifier = ref.read(audioLabelingProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("Audio Labeling")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: audioLabeling.isPicking
                  ? null
                  : () => ref
                        .read(audioLabelingProvider.notifier)
                        .pickAudioFile(),
              icon: audioLabeling.isPicking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(
                audioLabeling.isPicking ? '파일 선택중...' : audioLabeling.fileName,
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const SizedBox(height: 20),

            if (audioLabeling.filePath != null) ...[
              // Waveform
              audioLabeling.isWaveformLoading
                  ? const SizedBox(
                      height: 100,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : SizedBox(
                      height: 100,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (details) {
                              final box =
                                  context.findRenderObject() as RenderBox;
                              final local = box.globalToLocal(
                                details.globalPosition,
                              );
                              final dx = local.dx.clamp(
                                0.0,
                                constraints.maxWidth,
                              );
                              final ratio = (constraints.maxWidth == 0)
                                  ? 0.0
                                  : (dx / constraints.maxWidth);

                              final total =
                                  audioLabeling.duration.inMilliseconds;
                              final targetMs = (total * ratio).round();

                              ref
                                  .read(audioLabelingProvider.notifier)
                                  .seekTo(Duration(milliseconds: targetMs));
                            },
                            child: AudioFileWaveforms(
                              size: Size(
                                constraints.maxWidth,
                                100.0,
                              ),
                              playerController:
                                  audioLabelingNotifier.waveformController,
                              enableSeekGesture: false,
                              waveformType: WaveformType.fitWidth,
                              playerWaveStyle: const PlayerWaveStyle(
                                fixedWaveColor: Colors.grey,
                                liveWaveColor: Colors.blueAccent,
                                spacing: 3.5,
                                waveThickness: 2.5,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    audioLabelingNotifier.formatDuration(
                      audioLabeling.position,
                    ),
                  ),
                  Text(
                    audioLabelingNotifier.formatDuration(
                      audioLabeling.duration,
                    ),
                  ),
                ],
              ),

              // 재생 버튼
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '10초 뒤로',
                      iconSize: 36,
                      icon: const Icon(Icons.replay_10),
                      onPressed: () => ref
                          .read(audioLabelingProvider.notifier)
                          .seekBackward10(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      iconSize: 56,
                      icon: Icon(
                        audioLabeling.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                      ),
                      onPressed: () => ref
                          .read(audioLabelingProvider.notifier)
                          .togglePlayPause(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: '10초 앞으로',
                      iconSize: 36,
                      icon: const Icon(Icons.forward_10),
                      onPressed: () => ref
                          .read(audioLabelingProvider.notifier)
                          .seekForward10(),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 20),

            if (audioLabeling.filePath != null)
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: audioLabeling.tempOnset == null
                        ? Colors.blue
                        : Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final error = ref
                        .read(audioLabelingProvider.notifier)
                        .markTimestamp();
                    if (error != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error)));
                    }
                  },
                  child: Text(
                    audioLabeling.tempOnset == null
                        ? "시작점(Onset) 지정"
                        : "끝점(Offset) 지정 (시작: ${audioLabeling.getTempOnsetFormatted()})",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            const Text("구간 목록", style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: audioLabeling.segments.length,
                itemBuilder: (context, index) {
                  final segment = audioLabeling.segments[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text("${index + 1}")),
                      title: Text(
                        "${segment.getStartFormatted()} ~ ${segment.getEndFormatted()}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () => ref
                            .read(audioLabelingProvider.notifier)
                            .removeSegment(index),
                      ),
                    ),
                  );
                },
              ),
            ),

            ElevatedButton(
              onPressed:
                  audioLabeling.segments.isEmpty || audioLabeling.isUploading
                  ? null
                  : () async {
                      final msg = await ref
                          .read(audioLabelingProvider.notifier)
                          .uploadToServer();
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(msg)));

                        // 업로드 성공 시 화면 닫기
                        if (msg == '전송 완료') {
                          context.pop();
                        }
                      }
                    },
              child: audioLabeling.isUploading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text("전송 중..."),
                      ],
                    )
                  : const Text("서버 전송"),
            ),
          ],
        ),
      ),
    );
  }
}
