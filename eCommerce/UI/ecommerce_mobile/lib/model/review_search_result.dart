class ReviewSearchResult<T> {
  int? totalCount;
  List<T>? items;
  double averageRating;

  ReviewSearchResult({this.totalCount, this.items, this.averageRating = 0.0});
}
