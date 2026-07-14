/// Point d'entrée unique de la couche API.
///
/// Importez simplement `package:djorsit/api/api.dart` dans les modules pour
/// accéder au client centralisé, aux exceptions et à tous les services API,
/// ainsi qu'aux providers Riverpod correspondants.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'addresses_api.dart';
import 'auth_api.dart';
import 'axios_instance.dart';
import 'bookings_api.dart';
import 'catalog_api.dart';
import 'diagnostics_api.dart';
import 'interventions_api.dart';
import 'invoices_api.dart';
import 'notifications_api.dart';
import 'payments_api.dart';
import 'quotes_api.dart';
import 'referrals_api.dart';
import 'reviews_api.dart';
import 'uploads_api.dart';
import 'users_api.dart';

// Ré-exports pratiques.
export 'addresses_api.dart';
export 'api_config.dart';
export 'api_exception.dart';
export 'auth_api.dart';
export 'axios_instance.dart';
export 'bookings_api.dart';
export 'catalog_api.dart';
export 'diagnostics_api.dart';
export 'endpoints.dart';
export 'interventions_api.dart';
export 'invoices_api.dart';
export 'notifications_api.dart';
export 'payments_api.dart';
export 'quotes_api.dart';
export 'referrals_api.dart';
export 'reviews_api.dart';
export 'token_storage.dart';
export 'uploads_api.dart';
export 'users_api.dart';
export '../offline/offline.dart';
export '../upload/upload.dart';

// --- Providers Riverpod ---

/// Client HTTP centralisé (axiosInstance).
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient.instance);

final authApiProvider =
    Provider<AuthApi>((ref) => AuthApi(ref.watch(apiClientProvider)));

final usersApiProvider =
    Provider<UsersApi>((ref) => UsersApi(ref.watch(apiClientProvider)));

final catalogApiProvider =
    Provider<CatalogApi>((ref) => CatalogApi(ref.watch(apiClientProvider)));

final addressesApiProvider = Provider<AddressesApi>(
    (ref) => AddressesApi(ref.watch(apiClientProvider)));

final bookingsApiProvider =
    Provider<BookingsApi>((ref) => BookingsApi(ref.watch(apiClientProvider)));

final quotesApiProvider =
    Provider<QuotesApi>((ref) => QuotesApi(ref.watch(apiClientProvider)));

final interventionsApiProvider = Provider<InterventionsApi>(
    (ref) => InterventionsApi(ref.watch(apiClientProvider)));

final invoicesApiProvider =
    Provider<InvoicesApi>((ref) => InvoicesApi(ref.watch(apiClientProvider)));

final paymentsApiProvider =
    Provider<PaymentsApi>((ref) => PaymentsApi(ref.watch(apiClientProvider)));

final notificationsApiProvider = Provider<NotificationsApi>(
    (ref) => NotificationsApi(ref.watch(apiClientProvider)));

final referralsApiProvider = Provider<ReferralsApi>(
    (ref) => ReferralsApi(ref.watch(apiClientProvider)));

final diagnosticsApiProvider = Provider<DiagnosticsApi>(
    (ref) => DiagnosticsApi(ref.watch(apiClientProvider)));

final reviewsApiProvider =
    Provider<ReviewsApi>((ref) => ReviewsApi(ref.watch(apiClientProvider)));

final uploadsApiProvider =
    Provider<UploadsApi>((ref) => UploadsApi(ref.watch(apiClientProvider)));
