import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'models/query_audio_model.dart';
import 'query_audio_repository.dart';

class QueryAudioViewModel extends Notifier<PagingState<int, QueryAudioModel>> {
  QueryAudioViewModel(this.id);

  final int id;

  late final QueryAudioRepository _repository = ref.read(
    queryAudioRepositoryProvider,
  );
  static const _pageSize = 20;

  @override
  PagingState<int, QueryAudioModel> build() => PagingState();

  Future<List<QueryAudioModel>> fetchPage() async {
    if (state.isLoading) return state.items ?? [];
    state = state.copyWith(isLoading: true, error: null);
    final newKey = (state.keys?.last ?? 0) + 1;
    final newItems = await _repository.fetchItems(
      page: newKey,
      pageSize: _pageSize,
      support_audio_id: id,
    );
    final isLastPage = newItems.length < _pageSize;

    state = state.copyWith(
      pages: [...?state.pages, newItems],
      keys: [...?state.keys, newKey],
      isLoading: false,
      hasNextPage: !isLastPage,
    );
    return state.items ?? [];
  }

  Future<void> refresh() async {
    if (state.isLoading) return;
    state = PagingState();
    await fetchPage();
  }

  Future<void> startInference(int queryAudioId) async {
    _repository.startInference(queryAudioId);
  }
}

final queryAudioPagingControllerProvider = NotifierProvider.autoDispose
    .family<QueryAudioViewModel, PagingState<int, QueryAudioModel>, int>(
      QueryAudioViewModel.new,
    );
