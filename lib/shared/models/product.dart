/// Status unit inventaris di toko.
enum ProductUnitStatus {
  available('Tersedia'),
  rented('Disewa'),
  maintenance('Perawatan');

  const ProductUnitStatus(this.label);
  final String label;

  static ProductUnitStatus fromString(String value) {
    return ProductUnitStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => ProductUnitStatus.available,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.pricePerDay,
    required this.availableStock,
    required this.totalStock,
    required this.imageAsset,
    required this.capacityLabel,
    required this.weight,
    required this.materialSpec,
    required this.frameSpec,
    required this.packSize,
    required this.conditionNote,
    required this.status,
    this.isPopular = false,
    this.rentCount = 12,
    this.customImageBase64,
  });

  final String id;
  final String sku;
  final String name;
  final String category;
  final int pricePerDay;
  final int availableStock;
  final int totalStock;
  final String imageAsset;
  final String capacityLabel;
  final String weight;
  final String materialSpec;
  final String frameSpec;
  final String packSize;
  final String conditionNote;
  final ProductUnitStatus status;
  final bool isPopular;
  final int rentCount;
  final String? customImageBase64;

  Product copyWith({
    String? id,
    String? sku,
    String? name,
    String? category,
    int? pricePerDay,
    int? availableStock,
    int? totalStock,
    String? imageAsset,
    String? capacityLabel,
    String? weight,
    String? materialSpec,
    String? frameSpec,
    String? packSize,
    String? conditionNote,
    ProductUnitStatus? status,
    bool? isPopular,
    int? rentCount,
    String? customImageBase64,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      availableStock: availableStock ?? this.availableStock,
      totalStock: totalStock ?? this.totalStock,
      imageAsset: imageAsset ?? this.imageAsset,
      capacityLabel: capacityLabel ?? this.capacityLabel,
      weight: weight ?? this.weight,
      materialSpec: materialSpec ?? this.materialSpec,
      frameSpec: frameSpec ?? this.frameSpec,
      packSize: packSize ?? this.packSize,
      conditionNote: conditionNote ?? this.conditionNote,
      status: status ?? this.status,
      isPopular: isPopular ?? this.isPopular,
      rentCount: rentCount ?? this.rentCount,
      customImageBase64: customImageBase64 ?? this.customImageBase64,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'name': name,
        'category': category,
        'pricePerDay': pricePerDay,
        'availableStock': availableStock,
        'totalStock': totalStock,
        'imageAsset': imageAsset,
        'capacityLabel': capacityLabel,
        'weight': weight,
        'materialSpec': materialSpec,
        'frameSpec': frameSpec,
        'packSize': packSize,
        'conditionNote': conditionNote,
        'status': status.name,
        'isPopular': isPopular,
        'rentCount': rentCount,
        'customImageBase64': customImageBase64,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        sku: json['sku'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        pricePerDay: json['pricePerDay'] as int,
        availableStock: json['availableStock'] as int,
        totalStock: json['totalStock'] as int,
        imageAsset: json['imageAsset'] as String,
        capacityLabel: json['capacityLabel'] as String,
        weight: json['weight'] as String,
        materialSpec: json['materialSpec'] as String,
        frameSpec: json['frameSpec'] as String,
        packSize: json['packSize'] as String,
        conditionNote: json['conditionNote'] as String,
        status: ProductUnitStatus.fromString(json['status'] as String),
        isPopular: (json['isPopular'] as bool?) ?? false,
        rentCount: (json['rentCount'] as int?) ?? 10,
        customImageBase64: json['customImageBase64'] as String?,
      );
}
