/// Chemins des endpoints de l'API (relatifs à `ApiConfig.baseUrl`).
///
/// Miroir des contrôleurs NestJS du backend Djorsit.
class Endpoints {
  Endpoints._();

  // --- Auth ---
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String changePassword = '/auth/change-password';

  // --- Users ---
  static const String me = '/users/me';
  static const String proProfile = '/users/me/pro-profile';

  // --- Catalog ---
  static const String categories = '/catalog/categories';
  static String category(String id) => '/catalog/categories/$id';
  static const String services = '/catalog/services';
  static String service(String id) => '/catalog/services/$id';

  // --- Addresses ---
  static const String addresses = '/addresses';
  static String address(String id) => '/addresses/$id';

  // --- Bookings ---
  static const String bookings = '/bookings';
  static const String bookingsStats = '/bookings/stats';
  static String booking(String id) => '/bookings/$id';
  static String bookingStatus(String id) => '/bookings/$id/status';
  static String bookingCancel(String id) => '/bookings/$id/cancel';

  // --- Quotes ---
  static const String quotes = '/quotes';
  static String quote(String id) => '/quotes/$id';
  static String quoteNegotiate(String id) => '/quotes/$id/negotiate';
  static String quoteAccept(String id) => '/quotes/$id/accept';
  static String quoteReject(String id) => '/quotes/$id/reject';

  // --- Interventions ---
  static const String interventions = '/interventions';
  static String intervention(String id) => '/interventions/$id';
  static String interventionStatus(String id) => '/interventions/$id/status';
  static String interventionLocation(String id) =>
      '/interventions/$id/location';
  static String interventionMedia(String id) => '/interventions/$id/media';

  // --- Invoices ---
  static const String invoices = '/invoices';
  static const String invoicesSummary = '/invoices/summary';
  static String invoice(String id) => '/invoices/$id';

  // --- Payments ---
  static const String payments = '/payments';
  static const String paymentMethods = '/payments/methods';
  static String paymentMethod(String id) => '/payments/methods/$id';
  static String payment(String id) => '/payments/$id';
  static String paymentConfirm(String id) => '/payments/$id/confirm';
  static String paymentFail(String id) => '/payments/$id/fail';

  // --- Notifications ---
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';
  static String notification(String id) => '/notifications/$id';

  // --- Referrals ---
  static const String referralsMe = '/referrals/me';

  // --- Diagnostics ---
  static const String diagnostics = '/diagnostics';
  static String diagnostic(String id) => '/diagnostics/$id';

  // --- Uploads (UploadThing) ---
  static const String uploadthing = '/uploadthing';
  static const String uploadsConfig = '/uploads/config';
  static String uploadFile(String fileKey) => '/uploads/files/$fileKey';

  // --- Reviews ---
  static const String reviews = '/reviews';

  // --- Health ---
  static const String health = '/health';
}
