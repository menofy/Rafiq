/// Generic pagination result model
class PagedResult<T> {
  final List<T> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;

  PagedResult({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
  });

  /// Get total number of pages
  int get totalPages => (totalCount + pageSize - 1) ~/ pageSize;

  /// Check if there are more pages
  bool get hasNextPage => pageNumber < totalPages;

  /// Check if this is the first page
  bool get isFirstPage => pageNumber == 1;

  /// Check if this is the last page
  bool get isLastPage => pageNumber >= totalPages;

  /// Create PagedResult from JSON
  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final itemsJson = json['items'] as List? ?? [];

    return PagedResult(
      items:
          itemsJson.map((e) => fromJsonT(e as Map<String, dynamic>)).toList(),
      totalCount: json['totalCount'] as int? ?? 0,
      pageNumber: json['pageNumber'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
    );
  }

  /// Create PagedResult for an empty result
  factory PagedResult.empty() {
    return PagedResult(
      items: [],
      totalCount: 0,
      pageNumber: 1,
      pageSize: 20,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson(
    Object? Function(T) toJsonT,
  ) {
    return {
      'items': items.map(toJsonT).toList(),
      'totalCount': totalCount,
      'pageNumber': pageNumber,
      'pageSize': pageSize,
    };
  }

  /// Map items to different type
  PagedResult<U> map<U>(U Function(T) mapper) {
    return PagedResult(
      items: items.map(mapper).toList(),
      totalCount: totalCount,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }
}
