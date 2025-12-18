import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/audio_status.dart';
import 'result_viewmodel.dart';

class ResultScreen extends ConsumerWidget {
  final int? queryAudioId;

  const ResultScreen({super.key, this.queryAudioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (queryAudioId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('분석 결과')),
        body: const Center(
          child: Text('Query Audio ID가 없습니다'),
        ),
      );
    }

    final resultState = ref.watch(resultNotifierProvider(queryAudioId!));
    final resultNotifier = ref.read(
      resultNotifierProvider(queryAudioId!).notifier,
    );

    if (resultState.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('분석 결과')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (resultState.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('분석 결과')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(resultState.error!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => resultNotifier.loadQueryAudio(),
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }

    final queryAudio = resultState.queryAudio;
    if (queryAudio == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('분석 결과')),
        body: const Center(child: Text('데이터를 불러올 수 없습니다')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(queryAudio.audioName),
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
                      '파일명: ${queryAudio.audioName}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '생성일: ${queryAudio.createdAt.toString().substring(0, 19)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '상태: ${audioStatusToString(queryAudio.status)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: queryAudio.status == AudioStatus.completed
                            ? Colors.green
                            : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '감지된 구간: ${queryAudio.annotations.length}개',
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
            if (resultState.isWaveformLoading)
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

                        final totalMs = resultState.duration.inMilliseconds;
                        final targetMs = (totalMs * ratio).round();

                        resultNotifier.seekTo(Duration(milliseconds: targetMs));
                      },
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: 100,
                        child: AudioFileWaveforms(
                          size: Size(constraints.maxWidth, 100.0),
                          playerController: resultNotifier.waveformController,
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
                Text(resultNotifier.formatDuration(resultState.position)),
                Text(resultNotifier.formatDuration(resultState.duration)),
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
                    onPressed: () => resultNotifier.seekBackward10(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    iconSize: 56,
                    icon: Icon(
                      resultState.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                    onPressed: () => resultNotifier.togglePlayPause(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: '10초 앞으로',
                    iconSize: 36,
                    icon: const Icon(Icons.forward_10),
                    onPressed: () => resultNotifier.seekForward10(),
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
              child: queryAudio.annotations.isEmpty
                  ? const Center(
                      child: Text(
                        '감지된 구간이 없습니다',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: queryAudio.annotations.length,
                      itemBuilder: (context, index) {
                        final segment = queryAudio.annotations[index];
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
                              resultNotifier.seekTo(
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
