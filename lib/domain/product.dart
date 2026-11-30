import 'dart:convert';
import '../core/utils/dates.dart';

enum ProductStatus { unopened, ok, soon, expired, finished }

/// A skincare / haircare product you own: when you opened it, how long it
/// lasts (PAO), what it cost and which routine uses it.
class Product {
  const Product({
    required this.id,
    required this.name,
    this.emoji = '🧴',
    this.openedOn,
    this.shelfLifeMonths,
    this.price,
    this.routineId,
    this.finishedOn,
  });

  final String id;
  final String name;
  final String emoji;
  final DateTime? openedOn;
  final int? shelfLifeMonths; // "period after opening", 1..60
  final double? price;
  final String? routineId;
  final DateTime? finishedOn;

  /// Same day-of-month N months later, clamped (31 Jan + 1 month = 28/29 Feb).
  static DateTime addMonths(DateTime d, int n) {
    final first = DateTime(d.year, d.month + n, 1);
    final last = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, d.day > last ? last : d.day);
  }

  DateTime? get expiresOn =>
      openedOn == null || shelfLifeMonths == null ? null : addMonths(dayOnly(openedOn!), shelfLifeMonths!);

  int? daysLeft(DateTime now) => expiresOn == null ? null : daysBetween(now, expiresOn!);

  ProductStatus status(DateTime now, {int soonDays = 30}) {
    if (finishedOn != null) return ProductStatus.finished;
    if (openedOn == null) return ProductStatus.unopened;
    final left = daysLeft(now);
    if (left == null) return ProductStatus.ok;
    if (left < 0) return ProductStatus.expired;
    return left <= soonDays ? ProductStatus.soon : ProductStatus.ok;
  }

  /// 0..1 share of the shelf life already used (null when unknown).
  double? usedFraction(DateTime now) {
    if (openedOn == null || expiresOn == null) return null;
    final total = daysBetween(openedOn!, expiresOn!);
    if (total <= 0) return 1;
    return (daysBetween(openedOn!, now) / total).clamp(0.0, 1.0);
  }

  double? costPerUse(int uses) => price == null || uses <= 0 ? null : price! / uses;

  Product copyWith({
    String? name,
    String? emoji,
    DateTime? openedOn,
    bool clearOpened = false,
    int? shelfLifeMonths,
    bool clearShelfLife = false,
    double? price,
    bool clearPrice = false,
    String? routineId,
    bool clearRoutine = false,
    DateTime? finishedOn,
    bool clearFinished = false,
  }) =>
      Product(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        openedOn: clearOpened ? null : (openedOn ?? this.openedOn),
        shelfLifeMonths: clearShelfLife ? null : (shelfLifeMonths ?? this.shelfLifeMonths),
        price: clearPrice ? null : (price ?? this.price),
        routineId: clearRoutine ? null : (routineId ?? this.routineId),
        finishedOn: clearFinished ? null : (finishedOn ?? this.finishedOn),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        if (openedOn != null) 'opened': dayOnly(openedOn!).toIso8601String(),
        if (shelfLifeMonths != null) 'pao': shelfLifeMonths,
        if (price != null) 'price': price,
        if (routineId != null) 'routine': routineId,
        if (finishedOn != null) 'finished': dayOnly(finishedOn!).toIso8601String(),
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        emoji: (j['emoji'] as String?) ?? '🧴',
        openedOn: j['opened'] == null ? null : DateTime.parse(j['opened'] as String),
        shelfLifeMonths: (j['pao'] as num?)?.toInt(),
        price: (j['price'] as num?)?.toDouble(),
        routineId: j['routine'] as String?,
        finishedOn: j['finished'] == null ? null : DateTime.parse(j['finished'] as String),
      );
}

class ProductsState {
  const ProductsState([this.items = const []]);
  final List<Product> items;

  ProductsState upsert(Product p) {
    final i = items.indexWhere((e) => e.id == p.id);
    final next = [...items];
    if (i == -1) {
      next.add(p);
    } else {
      next[i] = p;
    }
    return ProductsState(next);
  }

  ProductsState remove(String id) => ProductsState([for (final p in items) if (p.id != id) p]);

  List<Product> expiringSoon(DateTime now, {int days = 30}) =>
      [for (final p in items) if (p.status(now, soonDays: days) == ProductStatus.soon || p.status(now) == ProductStatus.expired) p];

  String encode() => jsonEncode({'v': 1, 'items': [for (final p in items) p.toJson()]});

  /// Never throws; bad data yields an empty list.
  static ProductsState decode(String? raw) {
    if (raw == null || raw.isEmpty) return const ProductsState();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return ProductsState([for (final e in (j['items'] as List)) Product.fromJson((e as Map).cast<String, dynamic>())]);
    } catch (_) {
      return const ProductsState();
    }
  }
}
