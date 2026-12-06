enum ListingType {
  sale('Sale'),
  swap('Swap'),
  saleSwap('Sale & Swap');

  const ListingType(this.label);
  final String label;

  bool get allowsSale => this != ListingType.swap;
  bool get allowsSwap => this != ListingType.sale;
}

class ClothingItem {
  final String id;
  final String title;
  final String brand;
  final String category;
  final String size;
  final String condition;
  final String description;
  final double? price;
  final ListingType type;
  final String imageUrl;
  final String sellerName;
  final String sellerCity;
  final DateTime createdAt;
  final bool isSold;
  final bool isMine;
  final int likes;

  const ClothingItem({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.size,
    required this.condition,
    required this.description,
    required this.price,
    required this.type,
    required this.imageUrl,
    required this.sellerName,
    required this.sellerCity,
    required this.createdAt,
    this.isSold = false,
    this.isMine = false,
    this.likes = 0,
  });

  String get priceLabel => price == null ? 'Swap only' : formatPrice(price!);

  bool get canBeSwapped => type.allowsSwap && !isSold;

  ClothingItem copyWith({
    String? title,
    String? brand,
    String? category,
    String? size,
    String? condition,
    String? description,
    double? price,
    bool clearPrice = false,
    ListingType? type,
    String? imageUrl,
    bool? isSold,
  }) {
    return ClothingItem(
      id: id,
      title: title ?? this.title,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      size: size ?? this.size,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      price: clearPrice ? null : (price ?? this.price),
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      sellerName: sellerName,
      sellerCity: sellerCity,
      createdAt: createdAt,
      isSold: isSold ?? this.isSold,
      isMine: isMine,
      likes: likes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'brand': brand,
        'category': category,
        'size': size,
        'condition': condition,
        'description': description,
        'price': price,
        'type': type.name,
        'imageUrl': imageUrl,
        'sellerName': sellerName,
        'sellerCity': sellerCity,
        'createdAt': createdAt.toIso8601String(),
        'isSold': isSold,
        'isMine': isMine,
        'likes': likes,
      };

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'],
      title: json['title'],
      brand: json['brand'],
      category: json['category'],
      size: json['size'],
      condition: json['condition'],
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble(),
      type: ListingType.values.byName(json['type']),
      imageUrl: json['imageUrl'] ?? '',
      sellerName: json['sellerName'],
      sellerCity: json['sellerCity'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      isSold: json['isSold'] ?? false,
      isMine: json['isMine'] ?? false,
      likes: json['likes'] ?? 0,
    );
  }
}

String formatPrice(double price) {
  final text = price == price.roundToDouble()
      ? price.toStringAsFixed(0)
      : price.toStringAsFixed(2);
  return '$text zł';
}
