class PageResponse<T> {
  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  PageResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory PageResponse.fromJson(
    Object? data,
    T Function(Object?) itemFromJson,
  ) {
    if (data is List) {
      return PageResponse(
        content: data.map((e) => itemFromJson(e)).toList(),
        page: 0,
        size: data.length,
        totalElements: data.length,
        totalPages: 1,
      );
    }

    final json = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final items = json['items'] ?? json['content'];
    return PageResponse(
      content: (items as List?)?.map((e) => itemFromJson(e)).toList() ?? [],
      page: json['page'] as int? ?? 0,
      size: json['size'] as int? ?? 0,
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  bool get hasMore => page < totalPages - 1;
}
