import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../models/app_notification.dart';
import '../models/cart_item.dart';
import '../models/customer.dart';
import '../models/product.dart';
import '../models/rental_order.dart';
import '../repositories/cibo_repository.dart';
import '../repositories/local_storage_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences belum diinisialisasi di main.');
});

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
});

final ciboRepositoryProvider = Provider<CiboRepository>((ref) {
  return const CiboRepository();
});

class AppState {
  const AppState({
    required this.hasSeenOnboarding,
    required this.isCustomerLoggedIn,
    required this.isAdminLoggedIn,
    required this.currentCustomer,
    required this.adminStaffName,
    required this.adminStaffId,
    required this.pendingOtpEmail,
    required this.rentalStartDate,
    required this.rentalEndDate,
    required this.products,
    required this.cart,
    required this.orders,
    required this.customers,
    required this.notifications,
  });

  final bool hasSeenOnboarding;
  final bool isCustomerLoggedIn;
  final bool isAdminLoggedIn;
  final Customer currentCustomer;
  final String adminStaffName;
  final String adminStaffId;
  final String pendingOtpEmail;
  final DateTime rentalStartDate;
  final DateTime rentalEndDate;
  final List<Product> products;
  final List<CartItem> cart;
  final List<RentalOrder> orders;
  final List<Customer> customers;
  final List<AppNotification> notifications;

  int get rentalDays => AppFormatters.rentalDays(rentalStartDate, rentalEndDate);

  int get cartUnitCount => cart.fold(0, (sum, item) => sum + item.quantity);

  int get unreadNotificationCount =>
      notifications.where((n) => n.isUnread).length;

  Product? findProduct(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  RentalOrder? findOrder(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  int get cartDailyRate {
    int total = 0;
    for (final item in cart) {
      final p = findProduct(item.productId);
      if (p != null) {
        total += p.pricePerDay * item.quantity;
      }
    }
    return total;
  }

  int get cartSubtotal => cartDailyRate * rentalDays;
  int get cartDeposit => cart.isEmpty ? 0 : AppConstants.defaultDeposit;
  int get cartTotal => cartSubtotal + cartDeposit;

  AppState copyWith({
    bool? hasSeenOnboarding,
    bool? isCustomerLoggedIn,
    bool? isAdminLoggedIn,
    Customer? currentCustomer,
    String? adminStaffName,
    String? adminStaffId,
    String? pendingOtpEmail,
    DateTime? rentalStartDate,
    DateTime? rentalEndDate,
    List<Product>? products,
    List<CartItem>? cart,
    List<RentalOrder>? orders,
    List<Customer>? customers,
    List<AppNotification>? notifications,
  }) {
    return AppState(
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isCustomerLoggedIn: isCustomerLoggedIn ?? this.isCustomerLoggedIn,
      isAdminLoggedIn: isAdminLoggedIn ?? this.isAdminLoggedIn,
      currentCustomer: currentCustomer ?? this.currentCustomer,
      adminStaffName: adminStaffName ?? this.adminStaffName,
      adminStaffId: adminStaffId ?? this.adminStaffId,
      pendingOtpEmail: pendingOtpEmail ?? this.pendingOtpEmail,
      rentalStartDate: rentalStartDate ?? this.rentalStartDate,
      rentalEndDate: rentalEndDate ?? this.rentalEndDate,
      products: products ?? this.products,
      cart: cart ?? this.cart,
      orders: orders ?? this.orders,
      customers: customers ?? this.customers,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toJson() => {
        'hasSeenOnboarding': hasSeenOnboarding,
        'isCustomerLoggedIn': isCustomerLoggedIn,
        'isAdminLoggedIn': isAdminLoggedIn,
        'currentCustomer': currentCustomer.toJson(),
        'adminStaffName': adminStaffName,
        'adminStaffId': adminStaffId,
        'pendingOtpEmail': pendingOtpEmail,
        'rentalStartDate': rentalStartDate.toIso8601String(),
        'rentalEndDate': rentalEndDate.toIso8601String(),
        'products': products.map((e) => e.toJson()).toList(),
        'cart': cart.map((e) => e.toJson()).toList(),
        'orders': orders.map((e) => e.toJson()).toList(),
        'customers': customers.map((e) => e.toJson()).toList(),
        'notifications': notifications.map((e) => e.toJson()).toList(),
      };

  factory AppState.fromJson(
    Map<String, dynamic> json,
    CiboRepository repo,
  ) {
    final defaultCustomers = repo.initialCustomers();
    return AppState(
      hasSeenOnboarding: (json['hasSeenOnboarding'] as bool?) ?? false,
      isCustomerLoggedIn: (json['isCustomerLoggedIn'] as bool?) ?? false,
      isAdminLoggedIn: (json['isAdminLoggedIn'] as bool?) ?? false,
      currentCustomer: json['currentCustomer'] is Map<String, dynamic>
          ? Customer.fromJson(json['currentCustomer'] as Map<String, dynamic>)
          : defaultCustomers.first,
      adminStaffName:
          (json['adminStaffName'] as String?) ?? AppConstants.demoAdminName,
      adminStaffId:
          (json['adminStaffId'] as String?) ?? AppConstants.demoAdminId,
      pendingOtpEmail:
          (json['pendingOtpEmail'] as String?) ?? AppConstants.demoUserEmail,
      rentalStartDate: json['rentalStartDate'] != null
          ? DateTime.parse(json['rentalStartDate'] as String)
          : DateTime(2026, 8, 15),
      rentalEndDate: json['rentalEndDate'] != null
          ? DateTime.parse(json['rentalEndDate'] as String)
          : DateTime(2026, 8, 17),
      products: json['products'] is List
          ? (json['products'] as List<dynamic>)
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList()
          : repo.initialProducts(),
      cart: json['cart'] is List
          ? (json['cart'] as List<dynamic>)
              .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : repo.initialCart(),
      orders: json['orders'] is List
          ? (json['orders'] as List<dynamic>)
              .map((e) => RentalOrder.fromJson(e as Map<String, dynamic>))
              .toList()
          : repo.initialOrders(),
      customers: json['customers'] is List
          ? (json['customers'] as List<dynamic>)
              .map((e) => Customer.fromJson(e as Map<String, dynamic>))
              .toList()
          : defaultCustomers,
      notifications: json['notifications'] is List
          ? (json['notifications'] as List<dynamic>)
              .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
              .toList()
          : repo.initialNotifications(),
    );
  }

  factory AppState.initial(CiboRepository repo) {
    final customers = repo.initialCustomers();
    return AppState(
      hasSeenOnboarding: false,
      isCustomerLoggedIn: false,
      isAdminLoggedIn: false,
      currentCustomer: customers.first,
      adminStaffName: AppConstants.demoAdminName,
      adminStaffId: AppConstants.demoAdminId,
      pendingOtpEmail: AppConstants.demoUserEmail,
      rentalStartDate: DateTime(2026, 8, 15),
      rentalEndDate: DateTime(2026, 8, 17),
      products: repo.initialProducts(),
      cart: repo.initialCart(),
      orders: repo.initialOrders(),
      customers: customers,
      notifications: repo.initialNotifications(),
    );
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier({
    required CiboRepository repository,
    required LocalStorageService storage,
  })  : _storage = storage,
        super(_loadInitial(repository, storage));

  final LocalStorageService _storage;

  static AppState _loadInitial(
    CiboRepository repo,
    LocalStorageService storage,
  ) {
    final saved = storage.loadStateJson();
    if (saved != null) {
      try {
        return AppState.fromJson(saved, repo);
      } catch (_) {
        return AppState.initial(repo);
      }
    }
    return AppState.initial(repo);
  }

  void _update(AppState next) {
    state = next;
    _storage.saveStateJson(next.toJson());
  }

  void completeOnboarding() {
    _update(state.copyWith(hasSeenOnboarding: true));
  }

  void loginCustomer({required String emailOrPhone, String? displayName}) {
    final clean = emailOrPhone.trim();
    Customer? matched;
    for (final c in state.customers) {
      if (c.email.toLowerCase() == clean.toLowerCase() ||
          c.phone.replaceAll(RegExp(r'[\s\-]'), '') ==
              clean.replaceAll(RegExp(r'[\s\-]'), '')) {
        matched = c;
        break;
      }
    }
    final user = matched ??
        state.currentCustomer.copyWith(
          name: displayName ??
              (clean.contains('@')
                  ? _nameFromEmail(clean)
                  : state.currentCustomer.name),
          email: clean.contains('@') ? clean : state.currentCustomer.email,
          phone: !clean.contains('@') ? clean : state.currentCustomer.phone,
        );
    _update(state.copyWith(
      hasSeenOnboarding: true,
      isCustomerLoggedIn: true,
      currentCustomer: user,
    ));
  }

  void registerCustomer({
    required String name,
    required String email,
    required String phone,
  }) {
    final newCust = Customer(
      id: 'cust-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      totalRentals: 0,
      statusLabel: 'Baru',
      joinedLabel: 'Agu 2026',
    );
    final updatedCustomers = <Customer>[newCust, ...state.customers];
    _update(state.copyWith(
      hasSeenOnboarding: true,
      pendingOtpEmail: email.trim(),
      currentCustomer: newCust,
      customers: updatedCustomers,
    ));
  }

  void completeOtpVerification() {
    _update(state.copyWith(
      hasSeenOnboarding: true,
      isCustomerLoggedIn: true,
    ));
  }

  void updateCustomerProfile({
    required String name,
    required String phone,
    required String email,
  }) {
    final updated = state.currentCustomer.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
    );
    final list = state.customers
        .map((c) => c.id == updated.id ? updated : c)
        .toList();
    _update(state.copyWith(
      currentCustomer: updated,
      customers: list,
    ));
  }

  void logoutCustomer() {
    _update(state.copyWith(isCustomerLoggedIn: false));
  }

  bool loginAdmin({required String staffId, required String password}) {
    final id = staffId.trim().toLowerCase();
    final pass = password.trim();
    final validId = id == 'staf.kuningan' ||
        id == AppConstants.demoAdminEmail.toLowerCase() ||
        id == 'admin' ||
        id == 'admin@cibo.id';
    if (!validId || pass.length < 4) {
      return false;
    }
    _update(state.copyWith(
      isAdminLoggedIn: true,
      adminStaffId: id.contains('@') ? id.split('@').first : id,
      adminStaffName: AppConstants.demoAdminName,
    ));
    return true;
  }

  void logoutAdmin() {
    _update(state.copyWith(isAdminLoggedIn: false));
  }

  void updateRentalDates(DateTime start, DateTime end) {
    final normalizedEnd = end.isBefore(start) ? start : end;
    _update(state.copyWith(
      rentalStartDate: start,
      rentalEndDate: normalizedEnd,
    ));
  }

  void addToCart(String productId, {int quantity = 1}) {
    final product = state.findProduct(productId);
    if (product == null || product.availableStock <= 0) return;

    final existingIdx = state.cart.indexWhere((c) => c.productId == productId);
    final updated = List<CartItem>.from(state.cart);
    if (existingIdx >= 0) {
      final current = updated[existingIdx];
      final nextQty =
          (current.quantity + quantity).clamp(1, product.availableStock);
      updated[existingIdx] = current.copyWith(quantity: nextQty);
    } else {
      updated.add(CartItem(
        productId: productId,
        quantity: quantity.clamp(1, product.availableStock),
      ));
    }
    _update(state.copyWith(cart: updated));
  }

  void addPromoPackageToCart() {
    addToCart('p-tenda-ul-2p', quantity: 1);
    addToCart('p-carrier-60l', quantity: 2);
    addToCart('p-kompor-portable', quantity: 1);
  }

  void updateCartQuantity(String productId, int delta) {
    final product = state.findProduct(productId);
    final maxStock = product?.availableStock ?? 10;
    final updated = <CartItem>[];
    for (final item in state.cart) {
      if (item.productId != productId) {
        updated.add(item);
      } else {
        final nextQty = item.quantity + delta;
        if (nextQty > 0) {
          updated.add(item.copyWith(quantity: nextQty.clamp(1, maxStock)));
        }
      }
    }
    _update(state.copyWith(cart: updated));
  }

  void removeFromCart(String productId) {
    final updated =
        state.cart.where((item) => item.productId != productId).toList();
    _update(state.copyWith(cart: updated));
  }

  void clearCart() {
    _update(state.copyWith(cart: const <CartItem>[]));
  }

  RentalOrder createOrderFromCart({
    required PaymentMethod method,
    String note = '',
  }) {
    final rng = Random();
    final seq = (100 + rng.nextInt(899)).toString();
    final pickup = (1000 + rng.nextInt(8999)).toString();
    final now = DateTime.now();
    final orderId =
        'CBO-${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$seq';
    final days = state.rentalDays;

    final lineItems = <OrderLineItem>[];
    for (final ci in state.cart) {
      final p = state.findProduct(ci.productId);
      if (p != null) {
        lineItems.add(OrderLineItem(
          productId: p.id,
          productName: p.name,
          imageAsset: p.imageAsset,
          quantity: ci.quantity,
          pricePerDay: p.pricePerDay,
          days: days,
        ));
      }
    }

    final order = RentalOrder(
      id: orderId,
      pickupCode: 'CBO-$pickup',
      customerId: state.currentCustomer.id,
      customerName: state.currentCustomer.name,
      customerPhone: state.currentCustomer.phone,
      customerEmail: state.currentCustomer.email,
      startDate: state.rentalStartDate,
      endDate: state.rentalEndDate,
      createdAt: now,
      items: lineItems,
      deposit: AppConstants.defaultDeposit,
      paymentMethod: method,
      status: OrderStatus.unpaid,
      identityStatus: IdentityStatus.notReceived,
      note: note.trim(),
    );

    final notif = AppNotification(
      id: 'notif-${now.millisecondsSinceEpoch}',
      title: 'Pesanan baru dibuat',
      body:
          'Pesanan $orderId sebesar ${AppFormatters.rupiah(order.totalAmount)} menunggu pembayaran via ${method.label}.',
      timeLabel: 'Baru saja',
      type: NotificationType.info,
      isUnread: true,
      orderId: orderId,
    );

    _update(state.copyWith(
      orders: <RentalOrder>[order, ...state.orders],
      cart: const <CartItem>[],
      notifications: <AppNotification>[notif, ...state.notifications],
    ));

    return order;
  }

  void updateOrderPaymentMethod(String orderId, PaymentMethod method) {
    final orders = state.orders
        .map((o) => o.id == orderId ? o.copyWith(paymentMethod: method) : o)
        .toList();
    _update(state.copyWith(orders: orders));
  }

  void uploadPaymentProof({
    required String orderId,
    String? proofBase64,
    String? proofAsset,
    required String fileName,
  }) {
    final now = DateTime.now();
    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(
        status: OrderStatus.waitingVerification,
        proofBase64: proofBase64,
        proofAsset: proofAsset ?? AppAssets.buktiTransferSample,
        proofFileName: fileName,
        proofUploadedAt: now,
        clearRejectionReason: true,
      );
    }).toList();

    final notif = AppNotification(
      id: 'notif-${now.millisecondsSinceEpoch}',
      title: 'Bukti pembayaran terkirim',
      body:
          'Bukti transfer untuk pesanan $orderId ($fileName) sudah diterima dan sedang diperiksa admin.',
      timeLabel: 'Baru saja',
      type: NotificationType.info,
      isUnread: true,
      orderId: orderId,
    );

    _update(state.copyWith(
      orders: orders,
      notifications: <AppNotification>[notif, ...state.notifications],
    ));
  }

  void extendOrder(String orderId, int extraDays) {
    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      final newEnd = o.endDate.add(Duration(days: extraDays));
      final newDays = AppFormatters.rentalDays(o.startDate, newEnd);
      final updatedItems =
          o.items.map((item) => item.copyWith(days: newDays)).toList();
      return o.copyWith(endDate: newEnd, items: updatedItems);
    }).toList();
    _update(state.copyWith(orders: orders));
  }

  void reorderFromOrder(String orderId) {
    final order = state.findOrder(orderId);
    if (order == null) return;
    for (final item in order.items) {
      addToCart(item.productId, quantity: item.quantity);
    }
  }

  void markAllNotificationsRead() {
    final updated =
        state.notifications.map((n) => n.copyWith(isUnread: false)).toList();
    _update(state.copyWith(notifications: updated));
  }

  void markNotificationRead(String id) {
    final updated = state.notifications
        .map((n) => n.id == id ? n.copyWith(isUnread: false) : n)
        .toList();
    _update(state.copyWith(notifications: updated));
  }

  // ===================== ADMIN ACTIONS =====================

  void approvePayment(String orderId) {
    final target = state.findOrder(orderId);
    if (target == null) return;

    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(
        status: OrderStatus.readyForPickup,
        clearRejectionReason: true,
      );
    }).toList();

    final notif = AppNotification(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Pembayaran berhasil dikonfirmasi',
      body:
          'Pembayaran sebesar ${AppFormatters.rupiah(target.totalAmount)} untuk $orderId telah diverifikasi. Tunjukkan kode ${target.pickupCode} saat ambil alat.',
      timeLabel: 'Baru saja',
      type: NotificationType.paymentSuccess,
      isUnread: true,
      orderId: orderId,
    );

    _update(state.copyWith(
      orders: orders,
      notifications: <AppNotification>[notif, ...state.notifications],
    ));
  }

  void rejectPayment(String orderId, String reason) {
    final target = state.findOrder(orderId);
    if (target == null) return;
    final cleanReason = reason.trim().isEmpty
        ? 'Bukti pembayaran tidak jelas atau nominal tidak sesuai. Silakan unggah ulang.'
        : reason.trim();

    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(
        status: OrderStatus.rejected,
        rejectionReason: cleanReason,
      );
    }).toList();

    final notif = AppNotification(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Bukti pembayaran ditolak',
      body: 'Pesanan $orderId ditolak admin: $cleanReason',
      timeLabel: 'Baru saja',
      type: NotificationType.paymentRejected,
      isUnread: true,
      orderId: orderId,
    );

    _update(state.copyWith(
      orders: orders,
      notifications: <AppNotification>[notif, ...state.notifications],
    ));
  }

  void updateOrderIdentityStatus(
    String orderId,
    IdentityStatus status, {
    String? identityType,
  }) {
    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(
        identityStatus: status,
        identityType: identityType ?? o.identityType,
      );
    }).toList();
    _update(state.copyWith(orders: orders));
  }

  void handoverOrder(String orderId, {required String identityType}) {
    final target = state.findOrder(orderId);
    if (target == null) return;

    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(
        status: OrderStatus.rented,
        identityStatus: IdentityStatus.heldAtStore,
        identityType: identityType,
      );
    }).toList();

    // Kurangi stok tersedia di inventaris
    final products = state.products.map((p) {
      int rentedQty = 0;
      for (final item in target.items) {
        if (item.productId == p.id) rentedQty += item.quantity;
      }
      if (rentedQty == 0) return p;
      final nextAvail = (p.availableStock - rentedQty).clamp(0, p.totalStock);
      return p.copyWith(
        availableStock: nextAvail,
        status: nextAvail == 0 ? ProductUnitStatus.rented : p.status,
      );
    }).toList();

    _update(state.copyWith(orders: orders, products: products));
  }

  void completeReturn({
    required String orderId,
    required List<OrderLineItem> inspectedItems,
    required int damageFee,
    required String damageNote,
    String? damagePhotoBase64,
  }) {
    final target = state.findOrder(orderId);
    if (target == null) return;

    final orders = state.orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(
        status: OrderStatus.completed,
        identityStatus: IdentityStatus.returned,
        items: inspectedItems,
        damageFee: damageFee,
        damageNote: damageNote,
        damagePhotoBase64: damagePhotoBase64,
      );
    }).toList();

    // Kembalikan stok ke inventaris
    final products = state.products.map((p) {
      int returnedQty = 0;
      bool damaged = false;
      for (final item in inspectedItems) {
        if (item.productId == p.id) {
          returnedQty += item.quantity;
          if (item.returnCondition == ItemReturnCondition.damaged) {
            damaged = true;
          }
        }
      }
      if (returnedQty == 0) return p;
      final nextAvail =
          (p.availableStock + returnedQty).clamp(0, p.totalStock);
      return p.copyWith(
        availableStock: nextAvail,
        status: damaged
            ? ProductUnitStatus.maintenance
            : ProductUnitStatus.available,
      );
    }).toList();

    final refund = (target.deposit - (target.lateFee + damageFee))
        .clamp(0, target.deposit);
    final notif = AppNotification(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Pengembalian selesai & deposit cair',
      body:
          'Alat pesanan $orderId telah diterima kembali. Sisa deposit sebesar ${AppFormatters.rupiah(refund)} telah dikembalikan.',
      timeLabel: 'Baru saja',
      type: NotificationType.paymentSuccess,
      isUnread: true,
      orderId: orderId,
    );

    _update(state.copyWith(
      orders: orders,
      products: products,
      notifications: <AppNotification>[notif, ...state.notifications],
    ));
  }

  void addProduct(Product product) {
    _update(state.copyWith(products: <Product>[product, ...state.products]));
  }

  void updateProduct(Product product) {
    final products = state.products
        .map((p) => p.id == product.id ? product : p)
        .toList();
    _update(state.copyWith(products: products));
  }

  void deleteProduct(String productId) {
    final products = state.products.where((p) => p.id != productId).toList();
    final cart = state.cart.where((c) => c.productId != productId).toList();
    _update(state.copyWith(products: products, cart: cart));
  }

  static String _nameFromEmail(String email) {
    final local = email.split('@').first;
    final parts = local.split(RegExp(r'[._\-]'));
    return parts
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }

  /// Helper untuk decode base64 gambar dengan aman.
  static List<int>? tryDecodeBase64(String? data) {
    if (data == null || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }
}

final appStateProvider =
    StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier(
    repository: ref.watch(ciboRepositoryProvider),
    storage: ref.watch(localStorageProvider),
  );
});
