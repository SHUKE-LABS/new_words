import 'package:new_words/entities/page_data.dart';

/// Fetches the next items of a list that the server pages by offset.
///
/// The list can gain or lose items locally between requests, which shifts the
/// server's offsets. So the first page to request comes from the number of
/// loaded items rather than a stored counter, and items that are already
/// loaded are left out.
///
/// A page with nothing new moves on to the next one. An empty page ends the
/// list: `totalCount` is then the number of loaded items, whatever the server
/// reported.
///
/// [loaded] is read again after each request because the list can change while
/// one is in flight.
Future<({List<T> items, int totalCount})> fetchNextItems<T>({
  required Future<PageData<T>> Function(int pageNumber) fetchPage,
  required List<T> Function() loaded,
  required int Function(T item) idOf,
  required int pageSize,
}) async {
  for (var page = loaded().length ~/ pageSize + 1; ; page++) {
    final pageData = await fetchPage(page);
    if (pageData.dataList.isEmpty) {
      return (items: <T>[], totalCount: loaded().length);
    }

    final loadedIds = loaded().map(idOf).toSet();
    final newItems = pageData.dataList
        .where((item) => loadedIds.add(idOf(item)))
        .toList();
    if (newItems.isNotEmpty) {
      return (items: newItems, totalCount: pageData.totalCount);
    }
  }
}
