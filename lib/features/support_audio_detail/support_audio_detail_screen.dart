import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'support_audio_detail_viewmodel.dart';

class SupportAudioDetailScreen extends ConsumerWidget {
  final int? supportAudioId;

  const SupportAudioDetailScreen({super.key, this.supportAudioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (supportAudioId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('업로드된 파일')),
        body: const Center(
          child: Text('Support Audio ID가 없습니다'),
        ),
      );
    }

    final supportAudioState = ref.watch(
      supportAudioNotifierProvider(supportAudioId!),
    );
    final supportAudioNotifier = ref.read(
      supportAudioNotifierProvider(supportAudioId!).notifier,
    );

    if (supportAudioState.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('업로드된 파일')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (supportAudioState.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('업로드된 파일')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(supportAudioState.error!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => supportAudioNotifier.loadSupportAudio(),
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }

    final supportAudio = supportAudioState.supportAudio;
    if (supportAudio == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('업로드된 파일')),
        body: const Center(child: Text('데이터를 불러올 수 없습니다')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(supportAudio.audioName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Audio info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '파일명: ${supportAudio.audioName}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '생성일: ${supportAudio.createdAt.toString().substring(0, 19)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '감지된 구간: ${supportAudio.annotation.length}개',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Waveform visualization
            if (supportAudioState.isWaveformLoading)
              const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Container(
                height: 100,
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final box = context.findRenderObject() as RenderBox;
                        final local = box.globalToLocal(details.globalPosition);
                        final dx = local.dx.clamp(0.0, constraints.maxWidth);
                        final ratio = (constraints.maxWidth == 0)
                            ? 0.0
                            : (dx / constraints.maxWidth);

                        final totalMs =
                            supportAudioState.duration.inMilliseconds;
                        final targetMs = (totalMs * ratio).round();

                        supportAudioNotifier.seekTo(
                          Duration(milliseconds: targetMs),
                        );
                      },
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: 100,
                        child: AudioFileWaveforms(
                          size: Size(constraints.maxWidth, 100.0),
                          playerController:
                              supportAudioNotifier.waveformController,
                          enableSeekGesture: false,
                          waveformType: WaveformType.fitWidth,
                          playerWaveStyle: const PlayerWaveStyle(
                            fixedWaveColor: Colors.grey,
                            liveWaveColor: Colors.blueAccent,
                            spacing: 3.5,
                            waveThickness: 2.5,
                          ),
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
                  supportAudioNotifier.formatDuration(
                    supportAudioState.position,
                  ),
                ),
                Text(
                  supportAudioNotifier.formatDuration(
                    supportAudioState.duration,
                  ),
                ),
              ],
            ),

            // Playback controls
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: '10초 뒤로',
                    iconSize: 36,
                    icon: const Icon(Icons.replay_10),
                    onPressed: () => supportAudioNotifier.seekBackward10(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    iconSize: 56,
                    icon: Icon(
                      supportAudioState.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                    onPressed: () => supportAudioNotifier.togglePlayPause(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: '10초 앞으로',
                    iconSize: 36,
                    icon: const Icon(Icons.forward_10),
                    onPressed: () => supportAudioNotifier.seekForward10(),
                  ),
                ],
              ),
            ),

            const Divider(height: 20),

            const Text(
              '감지된 구간 목록',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Annotations list
            Expanded(
              child: supportAudio.annotation.isEmpty
                  ? const Center(
                      child: Text(
                        '감지된 구간이 없습니다',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: supportAudio.annotation.length,
                      itemBuilder: (context, index) {
                        final segment = supportAudio.annotation[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${index + 1}'),
                            ),
                            title: Text(
                              '${segment.getStartFormatted()} ~ ${segment.getEndFormatted()}',
                            ),
                            subtitle: Text(
                              '길이: ${(segment.end - segment.start).toStringAsFixed(2)}초',
                            ),
                            onTap: () {
                              // Seek to the start of this segment when tapped
                              final startMs = (segment.start * 1000).round();
                              supportAudioNotifier.seekTo(
                                Duration(milliseconds: startMs),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
