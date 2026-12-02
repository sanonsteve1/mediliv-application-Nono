/// Chemins de navigation GoRouter.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String auth = '/auth';

  static const String home = '/home';
  static const String services = '/services';
  static const String catalog = '/catalog';
  static const String product = '/product/:id';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String payment = '/payment';
  static const String yengaPayCheckout = '/yengapay-checkout';
  static const String orderConfirmationPath = '/order-confirmation/:id';
  static const String orders = '/orders';
  static const String orderTrackingPath = '/order-tracking/:id';

  static const String specialists = '/specialists';
  static const String specialistPath = '/specialist/:id';
  static const String appointmentBookingPath = '/appointment-booking/:specialistId';
  static const String appointmentReschedulePath = '/appointment-reschedule/:id';
  static const String appointments = '/appointments';

  static const String pharmacies = '/pharmacies';
  static const String pharmaciesOnDuty = '/pharmacies-on-duty';
  static const String healthCenters = '/health-centers';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String addresses = '/addresses';
  static const String favorites = '/favorites';
  static const String personalInfo = '/personal-info';
  static const String itinerary = '/itinerary';

  static const String loyaltyCard = '/loyalty-card';
  static const String loyaltyRewards = '/loyalty-rewards';
  static const String loyaltyHistory = '/loyalty-history';
  static const String staffLoyaltyScanner = '/staff/loyalty-scanner';
  static const String courierTours = '/courier';
  static const String courierTourPath = '/courier/:id';
  static const String adminResourcePath = '/admin/:resource';

  static String productDetail(String id) => '/product/$id';
  static String orderConfirmation(String id) => '/order-confirmation/$id';
  static String orderTracking(String id) => '/order-tracking/$id';
  static String courierTour(String id) => '/courier/$id';
  static String adminResource(String name) => '/admin/$name';
  static String specialistDetail(String id) => '/specialist/$id';
  static String appointmentBooking(String specialistId) =>
      '/appointment-booking/$specialistId';
  static String appointmentReschedule(String id) =>
      '/appointment-reschedule/$id';
}
