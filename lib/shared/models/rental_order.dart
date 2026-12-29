enum PaymentMethod {
  qris('QRIS'),
  briTransfer('Transfer Bank BRI');

  const PaymentMethod(this.label);
  final String label;

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => PaymentMethod.qris,
    );
  }
}

enum OrderStatus {
  unpaid('Belum Bayar'),
  waitingVerification('Menunggu Verifikasi'),
  rejected('Bukti Ditolak'),
  readyForPickup('Siap Ambil'),
  rented('Sedang Disewa'),
  overdue('Terlambat'),
  completed('Selesai'),
  cancelled('Dibatalkan');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => OrderStatus.unpaid,
    );
  }
}

enum IdentityStatus {
  notReceived('Belum diterima'),
  heldAtStore('Disimpan toko'),
  returned('Sudah dikembalikan');

  const IdentityStatus(this.label);
  final String label;

  static IdentityStatus fromString(String value) {
    return IdentityStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => IdentityStatus.notReceived,
    );
  }
}

enum ItemReturnCondition {
  good('Baik'),
  dirty('Kotor'),
  damaged('Rusak');

  const ItemReturnCondition(this.label);
  final String label;

  static ItemReturnCondition fromString(String value) {
    return ItemReturnCondition.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => ItemReturnCondition.good,
    );
  }
}

class OrderLineItem {
  const OrderLineItem({
    required this.productId,
    required this.productName,
    required this.imageAsset,
    required this.quantity,
    required this.pricePerDay,
    required this.days,
    this.returnCondition = ItemReturnCondition.good,
  });

  final String productId;
  final String productName;
  final String imageAsset;
  final int quantity;
  final int pricePerDay;
  final int days;
  final ItemReturnCondition returnCondition;

  int get subtotal => quantity * pricePerDay * days;

  OrderLineItem copyWith({
    int? quantity,
    int? days,
    ItemReturnCondition? returnCondition,
  }) {
    return OrderLineItem(
      productId: productId,
      productName: productName,
      imageAsset: imageAsset,
      quantity: quantity ?? this.quantity,
      pricePerDay: pricePerDay,
      days: days ?? this.days,
      returnCondition: returnCondition ?? this.returnCondition,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'imageAsset': imageAsset,
        'quantity': quantity,
        'pricePerDay': pricePerDay,
        'days': days,
        'returnCondition': returnCondition.name,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) => OrderLineItem(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        imageAsset: json['imageAsset'] as String,
        quantity: json['quantity'] as int,
        pricePerDay: json['pricePerDay'] as int,
        days: json['days'] as int,
        returnCondition: ItemReturnCondition.fromString(
          (json['returnCondition'] as String?) ?? 'good',
        ),
      );
}

class RentalOrder {
  const RentalOrder({
    required this.id,
    required this.pickupCode,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.items,
    required this.deposit,
    required this.paymentMethod,
    required this.status,
    required this.identityStatus,
    this.identityType,
    this.note = '',
    this.proofAsset,
    this.proofBase64,
    this.proofFileName,
    this.proofUploadedAt,
    this.rejectionReason,
    this.overdueDays = 0,
    this.damageFee = 0,
    this.damageNote = '',
    this.damagePhotoAsset,
    this.damagePhotoBase64,
    this.pickupScheduleTime = '08.00 WIB',
  });

  final String id;
  final String pickupCode;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final List<OrderLineItem> items;
  final int deposit;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final IdentityStatus identityStatus;
  final String? identityType;
  final String note;
  final String? proofAsset;
  final String? proofBase64;
  final String? proofFileName;
  final DateTime? proofUploadedAt;
  final String? rejectionReason;
  final int overdueDays;
  final int damageFee;
  final String damageNote;
  final String? damagePhotoAsset;
  final String? damagePhotoBase64;
  final String pickupScheduleTime;

  int get rentalDays {
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final e = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = e.difference(s).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  int get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  int get totalAmount => subtotal + deposit;
  int get totalUnits => items.fold(0, (sum, item) => sum + item.quantity);
  int get dailyRate =>
      items.fold(0, (sum, item) => sum + (item.pricePerDay * item.quantity));
  int get lateFee => overdueDays * 45000;
  int get totalFine => lateFee + damageFee;
  int get depositRefund => (deposit - totalFine).clamp(0, deposit);

  String get invoiceNumber =>
      'INV/CBO/${createdAt.year}/${createdAt.month.toString().padLeft(2, '0')}/${id.split('-').last}';

  String get itemsSummary {
    if (items.isEmpty) return 'Tidak ada alat';
    if (items.length == 1) {
      final first = items.first;
      return '${first.productName} (${first.quantity} unit)';
    }
    final extra = totalUnits - items.first.quantity;
    return '${items.first.productName} + $extra alat';
  }

  RentalOrder copyWith({
    DateTime? startDate,
    DateTime? endDate,
    List<OrderLineItem>? items,
    int? deposit,
    PaymentMethod? paymentMethod,
    OrderStatus? status,
    IdentityStatus? identityStatus,
    String? identityType,
    String? note,
    String? proofAsset,
    String? proofBase64,
    String? proofFileName,
    DateTime? proofUploadedAt,
    String? rejectionReason,
    bool clearRejectionReason = false,
    int? overdueDays,
    int? damageFee,
    String? damageNote,
    String? damagePhotoAsset,
    String? damagePhotoBase64,
  }) {
    return RentalOrder(
      id: id,
      pickupCode: pickupCode,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt,
      items: items ?? this.items,
      deposit: deposit ?? this.deposit,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      identityStatus: identityStatus ?? this.identityStatus,
      identityType: identityType ?? this.identityType,
      note: note ?? this.note,
      proofAsset: proofAsset ?? this.proofAsset,
      proofBase64: proofBase64 ?? this.proofBase64,
      proofFileName: proofFileName ?? this.proofFileName,
      proofUploadedAt: proofUploadedAt ?? this.proofUploadedAt,
      rejectionReason: clearRejectionReason
          ? null
          : (rejectionReason ?? this.rejectionReason),
      overdueDays: overdueDays ?? this.overdueDays,
      damageFee: damageFee ?? this.damageFee,
      damageNote: damageNote ?? this.damageNote,
      damagePhotoAsset: damagePhotoAsset ?? this.damagePhotoAsset,
      damagePhotoBase64: damagePhotoBase64 ?? this.damagePhotoBase64,
      pickupScheduleTime: pickupScheduleTime,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pickupCode': pickupCode,
        'customerId': customerId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerEmail': customerEmail,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'deposit': deposit,
        'paymentMethod': paymentMethod.name,
        'status': status.name,
        'identityStatus': identityStatus.name,
        'identityType': identityType,
        'note': note,
        'proofAsset': proofAsset,
        'proofBase64': proofBase64,
        'proofFileName': proofFileName,
        'proofUploadedAt': proofUploadedAt?.toIso8601String(),
        'rejectionReason': rejectionReason,
        'overdueDays': overdueDays,
        'damageFee': damageFee,
        'damageNote': damageNote,
        'damagePhotoAsset': damagePhotoAsset,
        'damagePhotoBase64': damagePhotoBase64,
        'pickupScheduleTime': pickupScheduleTime,
      };

  factory RentalOrder.fromJson(Map<String, dynamic> json) => RentalOrder(
        id: json['id'] as String,
        pickupCode: json['pickupCode'] as String,
        customerId: json['customerId'] as String,
        customerName: json['customerName'] as String,
        customerPhone: json['customerPhone'] as String,
        customerEmail: json['customerEmail'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        deposit: json['deposit'] as int,
        paymentMethod: PaymentMethod.fromString(json['paymentMethod'] as String),
        status: OrderStatus.fromString(json['status'] as String),
        identityStatus:
            IdentityStatus.fromString(json['identityStatus'] as String),
        identityType: json['identityType'] as String?,
        note: (json['note'] as String?) ?? '',
        proofAsset: json['proofAsset'] as String?,
        proofBase64: json['proofBase64'] as String?,
        proofFileName: json['proofFileName'] as String?,
        proofUploadedAt: json['proofUploadedAt'] != null
            ? DateTime.parse(json['proofUploadedAt'] as String)
            : null,
        rejectionReason: json['rejectionReason'] as String?,
        overdueDays: (json['overdueDays'] as int?) ?? 0,
        damageFee: (json['damageFee'] as int?) ?? 0,
        damageNote: (json['damageNote'] as String?) ?? '',
        damagePhotoAsset: json['damagePhotoAsset'] as String?,
        damagePhotoBase64: json['damagePhotoBase64'] as String?,
        pickupScheduleTime:
            (json['pickupScheduleTime'] as String?) ?? '08.00 WIB',
      );
}
