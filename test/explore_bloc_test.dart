import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/data/model/explore_model.dart';
import 'package:sasacation/data/repo/explore_repository.dart';
import 'package:sasacation/viewmodel/explore/explore_bloc.dart';

class _FakeExploreRepository extends ExploreRepository {
  _FakeExploreRepository(this.result);

  final ExploreRepoResult<List<ExploreItemModel>> result;

  @override
  Future<ExploreRepoResult<List<ExploreItemModel>>> getExplore(
      {String? category, String? search}) async {
    return result;
  }
}

void main() {
  test('explore load failure emits ExploreError instead of empty results',
      () async {
    final bloc = ExploreBloc(
      exploreRepository: _FakeExploreRepository(
        const ExploreRepoResult<List<ExploreItemModel>>.failure(
            'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'),
      ),
    );

    final emitted = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<ExploreLoading>(),
        isA<ExploreError>(),
      ]),
    );
    bloc.add(ExploreItemsRequested());
    await emitted;
    await bloc.close();
  });
}
