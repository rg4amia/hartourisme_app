import 'package:get/get.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/widgets/load_state.dart';
import '../domain/listing.dart';
import '../domain/listing_repository.dart';
import '../domain/search_filters.dart';

class ListingSearchController extends GetxController {
  ListingSearchController(this._repository);

  final ListingRepository _repository;

  final filters = const SearchFilters().obs;
  final results = Rx<LoadState<ListingPage>>(const Loading());
  final options = Rxn<ListingOptions>();
  final loadingMore = false.obs;
  final moreFailure = Rxn<Failure>();

  int _page = 1;

  /// Une réponse lente ne doit pas remplacer une recherche plus récente.
  int _search = 0;

  @override
  void onInit() {
    super.onInit();
    search(filters.value);
  }

  Future<void> search(SearchFilters value) async {
    final current = ++_search;
    filters.value = value;
    results.value = const Loading();
    loadingMore.value = false;
    moreFailure.value = null;
    if (options.value == null) _loadOptions();

    final result = await _repository.search(value);
    if (current != _search) return;
    _page = 1;
    results.value = switch (result) {
      Success(:final value) => Loaded(value),
      Failed(:final failure) => LoadFailed(failure),
    };
  }

  Future<void> retry() => search(filters.value);

  Future<void> loadMore() async {
    final state = results.value;
    if (state is! Loaded<ListingPage> ||
        !state.value.hasMore ||
        loadingMore.value) {
      return;
    }
    final current = _search;
    loadingMore.value = true;
    moreFailure.value = null;
    final result = await _repository.search(filters.value, page: _page + 1);
    if (current != _search) return;
    loadingMore.value = false;
    switch (result) {
      case Success(:final value):
        _page++;
        final known = {for (final item in state.value.items) item.id};
        results.value = Loaded(
          ListingPage(
            [
              ...state.value.items,
              ...value.items.where((item) => !known.contains(item.id)),
            ],
            total: value.total,
            hasMore: value.hasMore,
          ),
        );
      case Failed(:final failure):
        moreFailure.value = failure;
    }
  }

  Future<void> _loadOptions() async {
    if (await _repository.options() case Success(:final value)) {
      options.value = value;
    }
  }
}

class ListingController extends GetxController {
  ListingController(this._repository, this.id);

  final ListingRepository _repository;
  final String id;

  final listing = Rx<LoadState<Listing>>(const Loading());
  final availability = Rx<LoadState<Availability>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    listing.value = const Loading();
    await Future.wait([
      _repository.find(id).then((result) => listing.value = _state(result)),
      loadAvailability(),
    ]);
  }

  Future<void> loadAvailability() async {
    availability.value = const Loading();
    availability.value = _state(await _repository.availability(id));
  }

  LoadState<T> _state<T>(Result<T> result) => switch (result) {
    Success<T>(:final value) => Loaded(value),
    Failed<T>(:final failure) => LoadFailed(failure),
  };
}
