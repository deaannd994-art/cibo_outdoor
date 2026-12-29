import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cibo_outdoor/core/constants/app_assets.dart';
import 'package:cibo_outdoor/core/constants/app_constants.dart';
import 'package:cibo_outdoor/core/router/app_router.dart';
import 'package:cibo_outdoor/main.dart';
import 'package:cibo_outdoor/shared/models/product.dart';
import 'package:cibo_outdoor/shared/models/rental_order.dart';
import 'package:cibo_outdoor/shared/providers/app_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Splash screen renders and auto-redirects to Onboarding',
      (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const CiboOutdoorApp(),
      ),
    );

    expect(find.text('Cibo Outdoor'), findsOneWidget);
    expect(find.text('Menyiapkan katalog toko...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Lewati'), findsOneWidget);
  });

  testWidgets('Auth guard redirects unauthenticated admin route to admin login',
      (WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CiboOutdoorApp(),
      ),
    );

    container.read(appRouterProvider).go('/admin/dashboard');
    await tester.pumpAndSettle();

    expect(find.text('Masuk Panel Admin'), findsOneWidget);
  });

  test('State management: cart, order, payment verification sync, and CRUD',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(appStateProvider.notifier);

    // 1. Login customer & add item to cart
    notifier.loginCustomer(emailOrPhone: AppConstants.demoUserEmail);
    expect(container.read(appStateProvider).isCustomerLoggedIn, isTrue);

    final initialUnits = container.read(appStateProvider).cartUnitCount;
    notifier.addToCart('p-sleeping-bag', quantity: 2);
    expect(container.read(appStateProvider).cartUnitCount, initialUnits + 2);

    // 2. Create order & upload proof
    final order = notifier.createOrderFromCart(
      method: PaymentMethod.briTransfer,
      note: 'Siapkan pasak cadangan',
    );
    expect(container.read(appStateProvider).cart, isEmpty);
    expect(order.status, OrderStatus.unpaid);

    notifier.uploadPaymentProof(
      orderId: order.id,
      fileName: 'bukti-test.jpg',
    );
    expect(
      container.read(appStateProvider).findOrder(order.id)?.status,
      OrderStatus.waitingVerification,
    );

    // 3. Admin rejects then approves payment -> syncs directly to order
    final adminOk = notifier.loginAdmin(
      staffId: AppConstants.demoAdminId,
      password: AppConstants.demoAdminPassword,
    );
    expect(adminOk, isTrue);

    notifier.rejectPayment(order.id, 'Nominal kurang jelas');
    expect(
      container.read(appStateProvider).findOrder(order.id)?.status,
      OrderStatus.rejected,
    );
    expect(
      container.read(appStateProvider).findOrder(order.id)?.rejectionReason,
      'Nominal kurang jelas',
    );

    notifier.approvePayment(order.id);
    expect(
      container.read(appStateProvider).findOrder(order.id)?.status,
      OrderStatus.readyForPickup,
    );

    // 4. Inventory CRUD
    const newProduct = Product(
      id: 'p-test-headlamp',
      sku: 'HDL-01',
      name: 'Headlamp Waterproof 300lm',
      category: 'Aksesori',
      pricePerDay: 12000,
      availableStock: 5,
      totalStock: 5,
      imageAsset: AppAssets.komporPortable,
      capacityLabel: '1 Orang',
      weight: '0,12 kg',
      materialSpec: 'ABS Waterproof IPX6',
      frameSpec: 'USB-C Rechargeable',
      packSize: '8 × 5 cm',
      conditionNote: 'Baterai penuh',
      status: ProductUnitStatus.available,
    );
    notifier.addProduct(newProduct);
    expect(
      container.read(appStateProvider).findProduct('p-test-headlamp'),
      isNotNull,
    );

    notifier.updateProduct(newProduct.copyWith(pricePerDay: 15000));
    expect(
      container
          .read(appStateProvider)
          .findProduct('p-test-headlamp')
          ?.pricePerDay,
      15000,
    );

    notifier.deleteProduct('p-test-headlamp');
    expect(
      container.read(appStateProvider).findProduct('p-test-headlamp'),
      isNull,
    );
  });

  testWidgets('Desktop Catalog & Admin Dashboard render without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    container.read(appStateProvider.notifier).loginAdmin(
          staffId: AppConstants.demoAdminId,
          password: AppConstants.demoAdminPassword,
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CiboOutdoorApp(),
      ),
    );

    container.read(appRouterProvider).go('/katalog');
    await tester.pumpAndSettle();
    expect(find.text('Filter Alat'), findsOneWidget);
    expect(find.text('Tenda Dome 4 Orang'), findsWidgets);

    container.read(appRouterProvider).go('/admin/dashboard');
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Operasional'), findsOneWidget);
    expect(find.text('Pendapatan Bulanan'), findsOneWidget);
  });
}
