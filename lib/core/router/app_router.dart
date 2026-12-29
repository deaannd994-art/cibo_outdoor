import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_add_edit_product_screen.dart';
import '../../features/admin/admin_customers_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/admin_inventory_screen.dart';
import '../../features/admin/admin_login_screen.dart';
import '../../features/admin/admin_order_detail_screen.dart';
import '../../features/admin/admin_orders_screen.dart';
import '../../features/admin/admin_reports_screen.dart';
import '../../features/admin/admin_returns_screen.dart';
import '../../features/admin/admin_verification_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/otp_verification_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/cart/checkout_screen.dart';
import '../../features/catalog/catalog_screen.dart';
import '../../features/catalog/product_detail_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/orders/invoice_screen.dart';
import '../../features/orders/order_detail_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/payment/payment_bri_screen.dart';
import '../../features/payment/payment_method_screen.dart';
import '../../features/payment/payment_qris_screen.dart';
import '../../features/payment/payment_rejected_screen.dart';
import '../../features/payment/payment_verified_screen.dart';
import '../../features/payment/upload_proof_screen.dart';
import '../../features/payment/waiting_verification_screen.dart';
import '../../features/profile/notifications_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../shared/providers/app_providers.dart';
import '../theme/app_spacing.dart';

CustomTransitionPage<void> _smoothPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.surfaceEnter,
    reverseTransitionDuration: AppMotion.surfaceExit,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeOut).animate(animation),
        child: child,
      );
    },
  );
}

/// Notifier ringan untuk memberitahu GoRouter saat status auth berubah.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<bool>(
      appStateProvider.select((s) => s.isCustomerLoggedIn),
      (_, __) => notifyListeners(),
    );
    ref.listen<bool>(
      appStateProvider.select((s) => s.isAdminLoggedIn),
      (_, __) => notifyListeners(),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final appState = ref.read(appStateProvider);
      final loc = state.matchedLocation;

      // Guard Panel Admin
      if (loc.startsWith('/admin')) {
        final isLogin = loc == '/admin/login';
        if (!appState.isAdminLoggedIn && !isLogin) {
          return '/admin/login';
        }
        if (appState.isAdminLoggedIn && isLogin) {
          return '/admin/dashboard';
        }
        return null;
      }

      // Guard Checkout untuk memastikan penyewa sudah masuk akun
      if (loc == '/checkout' && !appState.isCustomerLoggedIn) {
        return '/masuk';
      }

      return null;
    },
    routes: [
      // ===================== AUTH & ONBOARDING =====================
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            _smoothPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            _smoothPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/masuk',
        pageBuilder: (context, state) =>
            _smoothPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/daftar',
        pageBuilder: (context, state) =>
            _smoothPage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: '/verifikasi-otp',
        pageBuilder: (context, state) =>
            _smoothPage(state, const OtpVerificationScreen()),
      ),
      GoRoute(
        path: '/lupa-kata-sandi',
        pageBuilder: (context, state) =>
            _smoothPage(state, const ForgotPasswordScreen()),
      ),

      // ===================== CUSTOMER EXPERIENCE =====================
      GoRoute(
        path: '/beranda',
        pageBuilder: (context, state) =>
            _smoothPage(state, const HomeScreen()),
      ),
      GoRoute(
        path: '/katalog',
        pageBuilder: (context, state) => _smoothPage(
          state,
          CatalogScreen(
            initialQuery: state.uri.queryParameters['q'] ?? '',
            initialCategory: state.uri.queryParameters['kategori'],
          ),
        ),
      ),
      GoRoute(
        path: '/produk/:id',
        pageBuilder: (context, state) => _smoothPage(
          state,
          ProductDetailScreen(productId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/keranjang',
        pageBuilder: (context, state) =>
            _smoothPage(state, const CartScreen()),
      ),
      GoRoute(
        path: '/checkout',
        pageBuilder: (context, state) =>
            _smoothPage(state, const CheckoutScreen()),
      ),

      // ===================== PEMBAYARAN =====================
      GoRoute(
        path: '/pembayaran/metode',
        pageBuilder: (context, state) => _smoothPage(
          state,
          PaymentMethodScreen(
            existingOrderId: state.uri.queryParameters['orderId'],
            checkoutNote: state.uri.queryParameters['catatan'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/pembayaran/qris/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          PaymentQrisScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/pembayaran/bri/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          PaymentBriScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/pembayaran/upload/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          UploadProofScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/pembayaran/menunggu/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          WaitingVerificationScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/pembayaran/terverifikasi/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          PaymentVerifiedScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/pembayaran/ditolak/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          PaymentRejectedScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),

      // ===================== PESANAN, INVOICE, PROFIL =====================
      GoRoute(
        path: '/pesanan',
        pageBuilder: (context, state) =>
            _smoothPage(state, const OrdersScreen()),
      ),
      GoRoute(
        path: '/pesanan/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          OrderDetailScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/invoice/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          InvoiceScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/notifikasi',
        pageBuilder: (context, state) =>
            _smoothPage(state, const NotificationsScreen()),
      ),
      GoRoute(
        path: '/profil',
        pageBuilder: (context, state) =>
            _smoothPage(state, const ProfileScreen()),
      ),

      // ===================== ADMIN PANEL =====================
      GoRoute(
        path: '/admin/login',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminLoginScreen()),
      ),
      GoRoute(
        path: '/admin/dashboard',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminDashboardScreen()),
      ),
      GoRoute(
        path: '/admin/verifikasi',
        pageBuilder: (context, state) => _smoothPage(
          state,
          AdminVerificationScreen(
            initialOrderId: state.uri.queryParameters['orderId'],
          ),
        ),
      ),
      GoRoute(
        path: '/admin/pesanan',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminOrdersScreen()),
      ),
      GoRoute(
        path: '/admin/pesanan/:orderId',
        pageBuilder: (context, state) => _smoothPage(
          state,
          AdminOrderDetailScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: '/admin/pengembalian',
        pageBuilder: (context, state) => _smoothPage(
          state,
          AdminReturnsScreen(
            initialOrderId: state.uri.queryParameters['orderId'],
          ),
        ),
      ),
      GoRoute(
        path: '/admin/barang',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminInventoryScreen()),
      ),
      GoRoute(
        path: '/admin/barang/tambah',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminAddEditProductScreen()),
      ),
      GoRoute(
        path: '/admin/barang/edit/:id',
        pageBuilder: (context, state) => _smoothPage(
          state,
          AdminAddEditProductScreen(productId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/admin/pelanggan',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminCustomersScreen()),
      ),
      GoRoute(
        path: '/admin/laporan',
        pageBuilder: (context, state) =>
            _smoothPage(state, const AdminReportsScreen()),
      ),
    ],
  );
});
