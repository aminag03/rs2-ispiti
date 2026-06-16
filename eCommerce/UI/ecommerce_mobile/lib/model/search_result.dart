class SearchResult<T> {
  int? totalCount;
  List<T>? items;
  double? totalSavedMoney; // neispravno - objasnjenje na backu

  SearchResult({this.totalCount, this.items, this.totalSavedMoney});
}
