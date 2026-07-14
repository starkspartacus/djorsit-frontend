import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api.dart';
import '../auth/auth_controller.dart';

/// Données partagées entre diagnostic → agenda → paiement.
class BookingFlowState {
  const BookingFlowState({
    this.serviceName = 'Nettoyage Complet',
    this.serviceId,
    this.categoryName,
    this.icon = 'cleaning_services',
    this.objectType = 'Siège de voiture',
    this.material = 'Tissu synthétique',
    this.description,
    this.mediaUrls = const [],
    this.diagnosticId,
    this.scheduledAt,
    this.basePrice = 85000,
    this.supplements = const [],
    this.address = 'Abidjan, Côte d\'Ivoire',
    this.bookingId,
    this.paymentId,
    this.paymentReference,
    this.paymentAmount,
    this.paidAt,
    this.offlineQueued = false,
  });

  final String serviceName;
  final String? serviceId;
  final String? categoryName;
  final String icon;
  final String objectType;
  final String? material;
  final String? description;
  final List<String> mediaUrls;
  final String? diagnosticId;
  final DateTime? scheduledAt;
  final int basePrice;
  final List<Map<String, dynamic>> supplements;
  final String address;
  final String? bookingId;
  final String? paymentId;
  final String? paymentReference;
  final int? paymentAmount;
  final DateTime? paidAt;
  final bool offlineQueued;

  int get totalAmount =>
      basePrice +
      supplements.fold<int>(0, (s, e) => s + ((e['amount'] as num?)?.toInt() ?? 0));

  BookingFlowState copyWith({
    String? serviceName,
    String? serviceId,
    String? categoryName,
    String? icon,
    String? objectType,
    String? material,
    String? description,
    List<String>? mediaUrls,
    String? diagnosticId,
    DateTime? scheduledAt,
    int? basePrice,
    List<Map<String, dynamic>>? supplements,
    String? address,
    String? bookingId,
    String? paymentId,
    String? paymentReference,
    int? paymentAmount,
    DateTime? paidAt,
    bool? offlineQueued,
  }) =>
      BookingFlowState(
        serviceName: serviceName ?? this.serviceName,
        serviceId: serviceId ?? this.serviceId,
        categoryName: categoryName ?? this.categoryName,
        icon: icon ?? this.icon,
        objectType: objectType ?? this.objectType,
        material: material ?? this.material,
        description: description ?? this.description,
        mediaUrls: mediaUrls ?? this.mediaUrls,
        diagnosticId: diagnosticId ?? this.diagnosticId,
        scheduledAt: scheduledAt ?? this.scheduledAt,
        basePrice: basePrice ?? this.basePrice,
        supplements: supplements ?? this.supplements,
        address: address ?? this.address,
        bookingId: bookingId ?? this.bookingId,
        paymentId: paymentId ?? this.paymentId,
        paymentReference: paymentReference ?? this.paymentReference,
        paymentAmount: paymentAmount ?? this.paymentAmount,
        paidAt: paidAt ?? this.paidAt,
        offlineQueued: offlineQueued ?? this.offlineQueued,
      );
}

/// Orchestration du parcours réservation (diagnostic, créneau, paiement).
class BookingFlowController extends Notifier<BookingFlowState> {
  DiagnosticsApi get _diagnostics => ref.read(diagnosticsApiProvider);
  BookingsApi get _bookings => ref.read(bookingsApiProvider);
  PaymentsApi get _payments => ref.read(paymentsApiProvider);
  AddressesApi get _addresses => ref.read(addressesApiProvider);

  @override
  BookingFlowState build() => const BookingFlowState();

  void setService({
    required String serviceName,
    String? serviceId,
    String? categoryName,
    String? icon,
  }) {
    state = state.copyWith(
      serviceName: serviceName,
      serviceId: serviceId,
      categoryName: categoryName,
      icon: icon,
      objectType: serviceName,
    );
  }

  void setDiagnosticDraft({
    String? objectType,
    String? material,
    String? description,
    List<String>? mediaUrls,
  }) {
    state = state.copyWith(
      objectType: objectType ?? state.objectType,
      material: material ?? state.material,
      description: description ?? state.description,
      mediaUrls: mediaUrls ?? state.mediaUrls,
    );
  }

  void setSchedule({required DateTime scheduledAt, int? basePrice}) {
    state = state.copyWith(
      scheduledAt: scheduledAt,
      basePrice: basePrice ?? state.basePrice,
    );
  }

  /// Crée le diagnostic photo côté API et stocke l'id.
  /// Retourne `true` si l'action a été mise en file hors ligne.
  Future<bool> submitDiagnostic() async {
    final res = await _diagnostics.create({
      'objectType': state.objectType,
      if (state.material != null) 'material': state.material,
      if (state.description != null && state.description!.isNotEmpty)
        'description': state.description,
      if (state.mediaUrls.isNotEmpty) 'mediaUrls': state.mediaUrls,
    });
    final map = Map<String, dynamic>.from(res as Map);
    final queued = isOfflineQueuedResponse(map);
    state = state.copyWith(
      diagnosticId: (map['id'] ?? map['_id'])?.toString(),
      offlineQueued: queued || state.offlineQueued,
    );
    return queued;
  }

  /// Résout l'adresse (première adresse enregistrée ou valeur par défaut).
  Future<String> _resolveAddress() async {
    try {
      final list = await _addresses.list();
      if (list.isNotEmpty) {
        final first = Map<String, dynamic>.from(list.first as Map);
        final label = first['label'] as String?;
        final line = first['fullAddress'] as String? ??
            first['street'] as String? ??
            label;
        if (line != null && line.isNotEmpty) return line;
      }
    } catch (_) {}
    return state.address;
  }

  /// Crée la réservation, initie et confirme le paiement.
  /// Retourne `true` si une ou plusieurs étapes ont été mises en file hors ligne.
  Future<bool> checkout({required String paymentMethod}) async {
    final scheduledAt =
        state.scheduledAt ?? DateTime.now().add(const Duration(days: 1));
    final fullAddress = await _resolveAddress();
    var queued = false;

    final bookingRes = await _bookings.create({
      'serviceName': state.serviceName,
      if (state.serviceId != null) 'serviceId': state.serviceId,
      if (state.categoryName != null) 'categoryName': state.categoryName,
      'icon': state.icon,
      'address': {'fullAddress': fullAddress, 'city': 'Abidjan'},
      'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      'basePrice': state.basePrice,
      if (state.supplements.isNotEmpty) 'supplements': state.supplements,
      if (state.description != null) 'notes': state.description,
      if (state.diagnosticId != null) 'diagnosticId': state.diagnosticId,
    });
    final booking = Map<String, dynamic>.from(bookingRes as Map);
    if (isOfflineQueuedResponse(booking)) queued = true;
    final bookingId = (booking['id'] ?? booking['_id'])?.toString();
    final amount =
        ((booking['totalAmount'] ?? state.totalAmount) as num).toInt();

    final user = ref.read(authControllerProvider).user;
    final paymentRes = await _payments.create({
      'amount': amount,
      'method': paymentMethod,
      if (bookingId != null) 'bookingId': bookingId,
      if (user?.phone.isNotEmpty == true) 'payerPhone': user!.phone,
    });
    final payment = Map<String, dynamic>.from(paymentRes as Map);
    if (isOfflineQueuedResponse(payment)) queued = true;
    final paymentId = (payment['id'] ?? payment['_id'])?.toString();

    Map<String, dynamic> confirmed = payment;
    if (paymentId != null && !isOfflineQueuedResponse(payment)) {
      confirmed = Map<String, dynamic>.from(
        await _payments.confirm(paymentId) as Map,
      );
      if (isOfflineQueuedResponse(confirmed)) queued = true;
    }

    state = state.copyWith(
      address: fullAddress,
      bookingId: bookingId,
      paymentId: paymentId,
      paymentReference: confirmed['reference'] as String? ??
          (queued ? 'LOCAL-${paymentId ?? bookingId}' : null),
      paymentAmount: amount,
      paidAt: queued
          ? null
          : DateTime.tryParse(confirmed['paidAt']?.toString() ?? '') ??
              DateTime.now(),
      offlineQueued: queued || state.offlineQueued,
    );
    return queued;
  }

  void reset() => state = const BookingFlowState();
}

final bookingFlowProvider =
    NotifierProvider<BookingFlowController, BookingFlowState>(
  BookingFlowController.new,
);

/// Méthodes de paiement UI → valeurs API.
const paymentMethodApiValues = ['wave', 'orange_money', 'card'];
