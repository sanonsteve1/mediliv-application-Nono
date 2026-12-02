import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mediliv/core/constants/app_routes.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/core/router/root_navigator_key.dart';
import 'package:mediliv/core/widgets/main_scaffold.dart';
import 'package:mediliv/core/widgets/role_shell_gates.dart';
import 'package:mediliv/features/admin/data/admin_schema.dart';
import 'package:mediliv/features/admin/presentation/pages/admin_list_page.dart';
import 'package:mediliv/features/appointments/presentation/pages/appointment_booking_page.dart';
import 'package:mediliv/features/appointments/presentation/pages/appointment_reschedule_page.dart';
import 'package:mediliv/features/authentication/presentation/pages/auth_page.dart';
import 'package:mediliv/features/cart/presentation/pages/cart_page.dart';
import 'package:mediliv/features/checkout/presentation/pages/checkout_page.dart';
import 'package:mediliv/features/courier/presentation/pages/courier_tour_page.dart';
import 'package:mediliv/features/courier/presentation/pages/courier_tours_page.dart';
import 'package:mediliv/features/health_centers/presentation/pages/health_centers_page.dart';
import 'package:mediliv/features/home/presentation/pages/services_page.dart';
import 'package:mediliv/features/loyalty/presentation/pages/loyalty_card_page.dart';
import 'package:mediliv/features/loyalty/presentation/pages/loyalty_history_page.dart';
import 'package:mediliv/features/loyalty/presentation/pages/loyalty_rewards_page.dart';
import 'package:mediliv/features/loyalty/presentation/pages/staff_loyalty_scanner_page.dart';
import 'package:mediliv/features/maps/domain/itinerary_destination.dart';
import 'package:mediliv/features/maps/presentation/pages/itinerary_page.dart';
import 'package:mediliv/features/notifications/presentation/pages/notifications_page.dart';
import 'package:mediliv/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:mediliv/features/order/presentation/pages/order_confirmation_page.dart';
import 'package:mediliv/features/order/presentation/pages/order_tracking_page.dart';
import 'package:mediliv/features/payment/presentation/pages/payment_page.dart';
import 'package:mediliv/features/payment/presentation/pages/yengapay_checkout_page.dart';
import 'package:mediliv/features/pharmacies/presentation/pages/pharmacies_on_duty_page.dart';
import 'package:mediliv/features/product/presentation/pages/product_detail_page.dart';
import 'package:mediliv/features/profile/presentation/pages/addresses_page.dart';
import 'package:mediliv/features/profile/presentation/pages/favorites_page.dart';
import 'package:mediliv/features/profile/presentation/pages/personal_info_page.dart';
import 'package:mediliv/features/profile/presentation/pages/profile_page.dart';
import 'package:mediliv/features/specialists/presentation/pages/specialist_detail_page.dart';
import 'package:mediliv/features/specialists/presentation/pages/specialists_page.dart';
import 'package:mediliv/features/splash/presentation/pages/splash_page.dart';

/// Configuration GoRouter Mediliv.
final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      name: 'welcome',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const WelcomePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.auth,
      name: 'auth',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const AuthPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offset = Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: 'home',
              builder: (context, state) => const ShellHomeGate(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.catalog,
              name: 'catalog',
              builder: (context, state) => const ShellCommandesGate(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.appointments,
              name: 'appointments',
              builder: (context, state) => const ShellPaiementsGate(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.orders,
              name: 'orders',
              builder: (context, state) => const ShellPharmaciesGate(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              name: 'profile',
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.product,
      name: 'product',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return ProductDetailPage(productId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.cart,
      name: 'cart',
      builder: (context, state) => const CartPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.checkout,
      name: 'checkout',
      builder: (context, state) => const CheckoutPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.payment,
      name: 'payment',
      builder: (context, state) => const PaymentPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.yengaPayCheckout,
      name: 'yengapay-checkout',
      builder: (context, state) => const YengaPayCheckoutPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.courierTours,
      name: 'courier-tours',
      builder: (context, state) => const CourierToursPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.courierTourPath,
      name: 'courier-tour',
      builder: (context, state) =>
          CourierTourPage(tourId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.orderConfirmationPath,
      name: 'order-confirmation',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return OrderConfirmationPage(orderId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.orderTrackingPath,
      name: 'order-tracking',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return OrderTrackingPage(orderId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.specialists,
      name: 'specialists',
      builder: (context, state) => const SpecialistsPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.specialistPath,
      name: 'specialist',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return SpecialistDetailPage(specialistId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.appointmentBookingPath,
      name: 'appointment-booking',
      builder: (context, state) {
        final id = state.pathParameters['specialistId'] ?? '';
        return AppointmentBookingPage(specialistId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.appointmentReschedulePath,
      name: 'appointment-reschedule',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return AppointmentReschedulePage(appointmentId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.pharmacies,
      name: 'pharmacies',
      builder: (context, state) => const PharmaciesOnDutyPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.pharmaciesOnDuty,
      name: 'pharmacies-on-duty',
      builder: (context, state) => const PharmaciesOnDutyPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.healthCenters,
      name: 'health-centers',
      builder: (context, state) => const HealthCentersPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.notifications,
      name: 'notifications',
      builder: (context, state) => const NotificationsPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.personalInfo,
      name: 'personal-info',
      builder: (context, state) => const PersonalInfoPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.addresses,
      name: 'addresses',
      builder: (context, state) => const AddressesPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.favorites,
      name: 'favorites',
      builder: (context, state) => const FavoritesPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.itinerary,
      name: 'itinerary',
      builder: (context, state) {
        final dest = state.extra;
        if (dest is! ItineraryDestination) {
          return const Scaffold(
            body: Center(
              child: Text('Destination d’itinéraire manquante.'),
            ),
          );
        }
        return ItineraryPage(destination: dest);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.services,
      name: 'services',
      builder: (context, state) => const ServicesPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.adminResourcePath,
      name: 'admin-resource',
      builder: (context, state) {
        final name = state.pathParameters['resource'] ?? '';
        for (final resource in AdminResource.values) {
          if (resource.name == name) {
            return AdminListPage(resource: resource);
          }
        }
        return const Scaffold(
          body: Center(child: Text('Section introuvable.')),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.loyaltyCard,
      name: 'loyalty-card',
      builder: (context, state) => loyaltyPointsEnabled
          ? const LoyaltyCardPage()
          : const _LoyaltyOffPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.loyaltyRewards,
      name: 'loyalty-rewards',
      builder: (context, state) => loyaltyRewardsEnabled
          ? const LoyaltyRewardsPage()
          : const _LoyaltyOffPage(
              message: 'Les récompenses ne sont pas encore ouvertes. '
                  'Vos points restent acquis.',
            ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.loyaltyHistory,
      name: 'loyalty-history',
      builder: (context, state) => loyaltyPointsEnabled
          ? const LoyaltyHistoryPage()
          : const _LoyaltyOffPage(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.staffLoyaltyScanner,
      name: 'staff-loyalty-scanner',
      builder: (context, state) => loyaltyPointsEnabled
          ? const StaffLoyaltyScannerPage()
          : const _LoyaltyOffPage(),
    ),
  ],
);

class _LoyaltyOffPage extends StatelessWidget {
  const _LoyaltyOffPage({
    this.message = 'Le programme de fidélité est momentanément désactivé.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
