// filepath: lib/features/inference/inference_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../router.dart';
import '../soundlist/widgets/item_card.dart';
import 'models/query_audio_model.dart';
import 'query_audio_upload_viewmodel.dart';
import 'query_audio_viewmodel.dart';

class QueryAudioScreen extends ConsumerWidget {
  final int? supportAudioId;

  const QueryAudioScreen({super.key, this.supportAudioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pagingController = ref.watch(
      queryAudioPagingControllerProvider(supportAudioId!),
    );
    final pagingNotifier = ref.read(
      queryAudioPagingControllerProvider(supportAudioId!).notifier,
    );

    final uploadState = ref.watch(inferenceUploadProvider);
    final uploadNotifier = ref.read(inferenceUploadProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          supportAudioId == null ? 'Query Audios' : 'Query for $supportAudioId',
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Button to view uploaded support audio
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (context.mounted) {
                      context.pushNamed(
                        Routes.supportDetail.name,
                        extra: supportAudioId,
                      );
                    }
                  },
                  icon: const Icon(Icons.library_music),
                  label: const Text('업로드된 파일 확인하기'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => pagingNotifier.refresh(),
                  child: PagedListView(
                    state: pagingController,
                    fetchNextPage: pagingNotifier.fetchPage,
                    builderDelegate: PagedChildBuilderDelegate<QueryAudioModel>(
                      itemBuilder: (context, item, index) => ItemCard(
                        audioName: item.audioName,
                        createdAt: item.createdAt,
                        status: item.status,
                        onResultPressed: () {
                          if (context.mounted) {
                            context.pushNamed(
                              Routes.result.name,
                              extra: item.id,
                            );
                          }
                        },
                        onStartPressed: () =>
                            pagingNotifier.startInference(item.id),
                      ),
                      noItemsFoundIndicatorBuilder: (context) => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('No query audios found'),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed:
                                  uploadState.isPicking ||
                                      uploadState.isUploading
                                  ? null
                                  : () async {
                                      final msg = await uploadNotifier
                                          .pickAndUpload(
                                            supportAudioId,
                                          );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                        // refresh list after upload
                                        await pagingNotifier.fetchPage();
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                shape: const CircleBorder(),
                                padding: const EdgeInsets.all(16),
                              ),
                              child: uploadState.isUploading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add, size: 28),
                            ),
                          ],
                        ),
                      ),
                      noMoreItemsIndicatorBuilder: (context) => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('No more query audios'),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed:
                                  uploadState.isPicking ||
                                      uploadState.isUploading
                                  ? null
                                  : () async {
                                      final msg = await uploadNotifier
                                          .pickAndUpload(
                                            supportAudioId,
                                          );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                        // refresh list after upload
                                        await pagingNotifier.fetchPage();
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                shape: const CircleBorder(),
                                padding: const EdgeInsets.all(16),
                              ),
                              child: uploadState.isUploading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add, size: 28),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
