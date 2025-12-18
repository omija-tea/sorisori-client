import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'models/support_audio_model.dart';
import 'support_audio.dart';

class SupportAudioViewModel
    extends Notifier<PagingState<int, SupportAudioModel>> {
  late final SupportAudioRepository _repository = ref.read(
    supportAudioRepositoryProvider,
  );
  static const _pageSize = 20;

  @override
  PagingState<int, SupportAudioModel> build() => PagingState();

  Future<List<SupportAudioModel>> fetchPage() async {
    if (state.isLoading) return state.items ?? [];
    state = state.copyWith(isLoading: true, error: null);
    final newKey = (state.keys?.last ?? 0) + 1;
    final newItems = await _repository.fetchItems(newKey, _pageSize);
    final isLastPage = newItems.length < _pageSize;
    log(isLastPage.toString());

    state = state.copyWith(
      pages: [...?state.pages, newItems],
      keys: [...?state.keys, newKey],
      isLoading: false,
      hasNextPage: !isLastPage,
    );
    return state.items ?? [];
  }

  /// Reset the paging state and fetch the first page again.
  /// Safe to call from UI pull-to-refresh.
  Future<void> refresh() async {
    if (state.isLoading) return;
    // Reset to an empty paging state so UI shows refreshing from scratch.
    state = PagingState();
    // Fetch the first page after reset.
    await fetchPage();
  }
}

final supportAudioPagingControllerProvider =
    NotifierProvider.autoDispose<
      SupportAudioViewModel,
      PagingState<int, SupportAudioModel>
    >(
      () => SupportAudioViewModel(),
    );
