import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'login_repository.dart';

class LoginViewModel extends AsyncNotifier<void> {
  late final LoginRepository _repository = ref.read(loginRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<String> signUp(String username) async {
    state = const AsyncValue.loading();
    try {
      final uuid = await _repository.signUp(username);
      state = const AsyncValue.data(null);
      return uuid;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

/// AsyncNotifierProvider를 사용해서 Provider 등록
final loginViewModelProvider =
    AsyncNotifierProvider.autoDispose<LoginViewModel, void>(
      () => LoginViewModel(),
    );
