import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../router.dart';
import '../../utils/sharedprefs.dart';
import 'models/support_audio_model.dart';
import 'support_audio_viewmodel.dart';
import 'widgets/item_card.dart';

class SupportAudioScreen extends ConsumerWidget {
  const SupportAudioScreen({super.key});

  void _logout(BuildContext context) async {
    // Remove stored auth key and navigate to login
    await SharedPrefs.remove('auth_key');
    if (context.mounted) {
      context.goNamed(Routes.login.name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supportAudioPagingController = ref.watch(
      supportAudioPagingControllerProvider,
    );
    final supportAudioPagingControllerNotifier = ref.read(
      supportAudioPagingControllerProvider.notifier,
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                children: [
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Material(
                      color: Colors.grey.shade200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _logout(context),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.logout,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      supportAudioPagingControllerNotifier.refresh(),
                  child: PagedListView(
                    state: supportAudioPagingController,
                    fetchNextPage:
                        supportAudioPagingControllerNotifier.fetchPage,
                    builderDelegate:
                        PagedChildBuilderDelegate<SupportAudioModel>(
                          itemBuilder: (context, item, index) => InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => context.pushNamed(
                              Routes.query.name,
                              extra: item.id,
                            ),
                            child: ItemCard(
                              audioName: item.audioName,
                              createdAt: item.createdAt,
                            ),
                          ),
                          noItemsFoundIndicatorBuilder: (context) => ItemCard(
                            audioName: 'No items found',
                            createdAt: DateTime.now(),
                          ),
                          noMoreItemsIndicatorBuilder: (context) => Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () =>
                                      context.pushNamed(Routes.upload.name),
                                  style: ElevatedButton.styleFrom(
                                    shape: const CircleBorder(),
                                    padding: const EdgeInsets.all(16),
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Icon(Icons.add, size: 28),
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
