/// Résultat paginé standard renvoyé par l'API backend.
class Paginated<T> {
  const Paginated({required this.items, required this.meta});

  final List<T> items;
  final PaginatedMeta meta;

  factory Paginated.fromJson(
    dynamic json,
    T Function(Map<String, dynamic> item) mapper,
  ) {
    if (json is List) {
      final items = json
          .map((e) => mapper(Map<String, dynamic>.from(e as Map)))
          .toList();
      return Paginated(
        items: items,
        meta: PaginatedMeta(
          total: items.length,
          page: 1,
          limit: items.length,
          totalPages: 1,
          hasNextPage: false,
          hasPrevPage: false,
        ),
      );
    }

    final map = Map<String, dynamic>.from(json as Map);
    final rawItems = (map['items'] as List?) ?? const [];
    final rawMeta = Map<String, dynamic>.from(
      (map['meta'] as Map?) ?? const {},
    );
    return Paginated(
      items: rawItems
          .map((e) => mapper(Map<String, dynamic>.from(e as Map)))
          .toList(),
      meta: PaginatedMeta.fromJson(rawMeta, fallbackTotal: rawItems.length),
    );
  }
}

class PaginatedMeta {
  const PaginatedMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory PaginatedMeta.fromJson(
    Map<String, dynamic> json, {
    required int fallbackTotal,
  }) {
    final total = (json['total'] as num?)?.toInt() ?? fallbackTotal;
    final limit = (json['limit'] as num?)?.toInt() ?? fallbackTotal;
    final page = (json['page'] as num?)?.toInt() ?? 1;
    final totalPages = (json['totalPages'] as num?)?.toInt() ??
        (limit > 0 ? (total / limit).ceil().clamp(1, 9999) : 1);
    return PaginatedMeta(
      total: total,
      page: page,
      limit: limit,
      totalPages: totalPages,
      hasNextPage: json['hasNextPage'] as bool? ?? page < totalPages,
      hasPrevPage: json['hasPrevPage'] as bool? ?? page > 1,
    );
  }
}
