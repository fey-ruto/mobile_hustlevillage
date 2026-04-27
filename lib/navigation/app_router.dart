import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Auth
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/sign_in_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../services/auth_service.dart';

// Home
import '../features/home/screens/home_screen.dart';

// Services
import '../features/services/screens/services_screen.dart';
import '../features/services/screens/service_detail_screen.dart';

// Profile
import '../features/profile/screens/hustler_profile_screen.dart';
import '../features/profile/screens/my_profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';

// Chat
import '../features/chat/screens/inbox_screen.dart';
import '../features/chat/screens/chat_screen.dart';

// Booking
import '../features/booking/screens/booking_confirmation_screen.dart';
import '../features/booking/screens/order_tracking_screen.dart';

// Dashboard
import '../features/dashboard/screens/hustler_dashboard_screen.dart';

// Payment
import '../features/payment/screens/payment_screen.dart';
import '../features/payment/screens/payment_success_screen.dart';

// Admin
import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/admin/screens/admin_user_detail_screen.dart';
import '../features/dashboard/screens/add_service_screen.dart';
import '../features/dashboard/screens/edit_service_screen.dart';
import '../models/service_model.dart';

// ── Route name constants ──────────────────────────────────────────────────────
class AppRoutes {
  AppRoutes._();

  static const String splash               = '/';
  static const String signIn              = '/sign-in';
  static const String register            = '/register';
  static const String home                = '/home';
  static const String services            = '/services';
  static const String serviceDetail       = '/services/:id';
  static const String hustlerProfile      = '/profile/:id';
  static const String inbox               = '/inbox';
  static const String chat                = '/inbox/:id';
  static const String bookingConfirmation = '/booking-confirmation';
  static const String hustlerDashboard    = '/dashboard';
  static const String payment             = '/payment';
  static const String paymentSuccess      = '/payment-success';
  static const String myProfile           = '/my-profile';
  static const String editProfile         = '/edit-profile';
  static const String adminDashboard      = '/admin';
  static const String adminUserDetail     = '/admin/user/:id';
  static const String addService          = '/add-service';
  static const String editService         = '/edit-service';
  static const String trackOrder          = '/track-order/:id';
}

// ── Auth refresh notifier — tells GoRouter to re-run redirect on auth change ──
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    _sub = FirebaseAuth.instance
        .authStateChanges()
        .listen((_) => notifyListeners());
  }
  late final StreamSubscription<User?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

// ── Router Provider ───────────────────────────────────────────────────────────
//
// IMPORTANT: do NOT call ref.watch() for authStateProvider or currentUserProvider
// here. Watching those causes Riverpod to recreate GoRouter every time auth state
// or user data changes, which resets the router to initialLocation (splash).
// Instead we create GoRouter once and use refreshListenable so it re-evaluates
// the redirect in-place without recreating the router object.
//
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthRefreshNotifier();
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation:     AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable:   notifier,

    redirect: (context, state) async {
      final user         = FirebaseAuth.instance.currentUser;
      final isLoggedIn   = user != null;
      final currentPath  = state.matchedLocation;
      final isAuthRoute  =
          currentPath == AppRoutes.signIn   ||
          currentPath == AppRoutes.register ||
          currentPath == AppRoutes.splash;
      final isAdminRoute = currentPath.startsWith('/admin');

      // Not logged in — send to sign in (except if already on auth screen)
      if (!isLoggedIn && !isAuthRoute) return AppRoutes.signIn;

      // For auth screens or admin-only screens, fetch role from Firestore
      if (isLoggedIn && (isAuthRoute || isAdminRoute)) {
        String role = '';
        try {
          final data = await AuthService()
              .getUserData(user.uid)
              .timeout(const Duration(seconds: 6));
          role = data?['role'] as String? ?? '';
        } catch (_) {}

        // Role not yet available — stay put; refreshListenable will retry
        if (role.isEmpty) return null;

        if (isAuthRoute) {
          if (role == 'admin')   return AppRoutes.adminDashboard;
          if (role == 'hustler') return AppRoutes.hustlerDashboard;
          return AppRoutes.home;
        }

        if (isAdminRoute && role != 'admin') return AppRoutes.home;
      }

      return null;
    },

    routes: [

      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path:    AppRoutes.splash,
        name:    'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path:        AppRoutes.signIn,
        name:        'signIn',
        pageBuilder: (context, state) =>
            _fadeTransition(state, const SignInScreen()),
      ),
      GoRoute(
        path:        AppRoutes.register,
        name:        'register',
        pageBuilder: (context, state) =>
            _slideTransition(state, const RegisterScreen()),
      ),

      // ── Main App ──────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.home,
        name:        'home',
        pageBuilder: (context, state) =>
            _fadeTransition(state, const HomeScreen()),
      ),

      // ── Services ──────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.services,
        name:        'services',
        pageBuilder: (context, state) =>
            _slideTransition(state, const ServicesScreen()),
      ),
      GoRoute(
        path:        AppRoutes.serviceDetail,
        name:        'serviceDetail',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideTransition(state, ServiceDetailScreen(serviceId: id));
        },
      ),

      // ── Profile ───────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.hustlerProfile,
        name:        'hustlerProfile',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideTransition(
            state, HustlerProfileScreen(hustlerId: id),
          );
        },
      ),

      // ── Chat ──────────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.inbox,
        name:        'inbox',
        pageBuilder: (context, state) =>
            _slideTransition(state, const InboxScreen()),
      ),
      GoRoute(
        path:        AppRoutes.chat,
        name:        'chat',
        pageBuilder: (context, state) {
          final id    = state.pathParameters['id'] ?? '';
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return _slideTransition(
            state,
            ChatScreen(
              conversationId: id,
              sellerId:        extra['sellerId']   as String? ?? '',
              sellerName:      extra['sellerName'] as String? ?? '',
            ),
          );
        },
      ),

      // ── Booking ───────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.bookingConfirmation,
        name:        'bookingConfirmation',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return _slideTransition(
            state, BookingConfirmationScreen(orderData: extra),
          );
        },
      ),

      // ── Order Tracking ───────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.trackOrder,
        name:        'trackOrder',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideTransition(state, OrderTrackingScreen(orderId: id));
        },
      ),

      // ── Hustler Dashboard ─────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.hustlerDashboard,
        name:        'hustlerDashboard',
        pageBuilder: (context, state) =>
            _fadeTransition(state, const HustlerDashboardScreen()),
      ),

      // ── Payment ───────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.payment,
        name:        'payment',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return _slideTransition(state, PaymentScreen(serviceData: extra));
        },
      ),
      GoRoute(
        path:        AppRoutes.paymentSuccess,
        name:        'paymentSuccess',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return _fadeTransition(
            state, PaymentSuccessScreen(receiptData: extra),
          );
        },
      ),

      // ── My Profile ───────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.myProfile,
        name:        'myProfile',
        pageBuilder: (context, state) =>
            _slideTransition(state, const MyProfileScreen()),
      ),
      GoRoute(
        path:        AppRoutes.editProfile,
        name:        'editProfile',
        pageBuilder: (context, state) =>
            _slideTransition(state, const EditProfileScreen()),
      ),

      // ── Add Service ──────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.addService,
        name:        'addService',
        pageBuilder: (context, state) =>
            _slideTransition(state, const AddServiceScreen()),
      ),

      // ── Edit Service ─────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.editService,
        name:        'editService',
        pageBuilder: (context, state) {
          final service = state.extra as ServiceModel;
          return _slideTransition(state, EditServiceScreen(service: service));
        },
      ),

      // ── Admin ─────────────────────────────────────────────────────────────
      GoRoute(
        path:        AppRoutes.adminDashboard,
        name:        'adminDashboard',
        pageBuilder: (context, state) =>
            _fadeTransition(state, const AdminDashboardScreen()),
      ),
      GoRoute(
        path:        AppRoutes.adminUserDetail,
        name:        'adminUserDetail',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _slideTransition(
            state, AdminUserDetailScreen(userId: id),
          );
        },
      ),
    ],

    // ── 404 fallback ──────────────────────────────────────────────────────────
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFFFAF3E8),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '404',
              style: TextStyle(
                fontSize:   64,
                fontWeight: FontWeight.w900,
                color:      Color(0xFF1B5E35),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Page not found',
              style: TextStyle(color: Color(0xFF888888)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

// ── Transition Helpers ────────────────────────────────────────────────────────
CustomTransitionPage<void> _fadeTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key:   state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondary, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

CustomTransitionPage<void> _slideTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key:   state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondary, child) =>
        SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end:   Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve:  Curves.easeOutCubic,
          )),
          child: child,
        ),
  );
}