import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../app/theme/app_colors.dart';
import 'models.dart';

/// Utilitaires de conversion JSON API → modèles UI.
class ApiMappers {
  ApiMappers._();

  static final _dateFmt = DateFormat('dd/MM/yyyy');
  static final _dateTimeFmt = DateFormat('dd/MM/yyyy · HH:mm');

  static IconData icon(String? key) => switch (key) {
        'home' || 'home_work' => Symbols.home,
        'apartment' => Symbols.apartment,
        'business' || 'corporate_fare' => Symbols.corporate_fare,
        'window' || 'window_cleaning' => Symbols.window,
        'yard' || 'grass' => Symbols.yard,
        'local_laundry_service' || 'dry_cleaning' => Symbols.local_laundry_service,
        'water_drop' => Symbols.water_drop,
        'cleaning' => Symbols.cleaning,
        _ => Symbols.cleaning_services,
      };

  static Color notificationColor(String? type) => switch (type) {
        'booking' => AppColors.primary,
        'quote' => AppColors.tertiary,
        'intervention' => AppColors.secondary,
        'invoice' => AppColors.primaryContainer,
        'payment' => AppColors.success,
        'referral' => AppColors.tertiary,
        _ => AppColors.onSurfaceVariant,
      };

  static IconData notificationIcon(String? type) => switch (type) {
        'booking' => Symbols.event_available,
        'quote' => Symbols.request_quote,
        'intervention' => Symbols.location_on,
        'invoice' => Symbols.receipt_long,
        'payment' => Symbols.payments,
        'referral' => Symbols.card_giftcard,
        _ => Symbols.notifications,
      };

  static String formatDate(dynamic value) {
    final dt = _parseDate(value);
    if (dt == null) return '';
    return _dateFmt.format(dt);
  }

  static String formatDateTime(dynamic value) {
    final dt = _parseDate(value);
    if (dt == null) return '';
    return _dateTimeFmt.format(dt);
  }

  static String timeAgo(dynamic value) {
    final dt = _parseDate(value);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';
    return formatDate(dt);
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static BookingStatus bookingStatus(String? status) => switch (status) {
        'in_progress' => BookingStatus.enCours,
        'confirmed' || 'pending' => BookingStatus.planifie,
        'completed' => BookingStatus.termine,
        'cancelled' => BookingStatus.annule,
        _ => BookingStatus.planifie,
      };

  static QuoteStatus quoteStatus(String? status) => switch (status) {
        'countered' => QuoteStatus.contreProposition,
        'pending' => QuoteStatus.enAttente,
        'accepted' || 'rejected' || 'expired' => QuoteStatus.enAttenteReponse,
        _ => QuoteStatus.enAttente,
      };

  static InvoiceStatus invoiceStatus(String? status) => switch (status) {
        'paid' => InvoiceStatus.payee,
        _ => InvoiceStatus.enAttente,
      };

  static InterventionSlotType interventionType(String? serviceName) {
    final s = (serviceName ?? '').toLowerCase();
    if (s.contains('bureau') || s.contains('office')) {
      return InterventionSlotType.bureaux;
    }
    if (s.contains('vitre') || s.contains('window')) {
      return InterventionSlotType.vitres;
    }
    if (s.contains('urgent')) return InterventionSlotType.urgent;
    return InterventionSlotType.residentiel;
  }
}
