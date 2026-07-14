import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../app/theme/app_colors.dart';
import 'api_mappers.dart';

/// Modèles de données de l'app (UI + mappers API).

enum UserRole { client, pro, admin }

extension UserRoleX on UserRole {
  /// Valeur envoyée/reçue par l'API backend.
  String get apiValue => switch (this) {
        UserRole.client => 'client',
        UserRole.pro => 'pro',
        UserRole.admin => 'admin',
      };

  static UserRole fromApi(String? value) => switch (value) {
        'pro' => UserRole.pro,
        'admin' => UserRole.admin,
        _ => UserRole.client,
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.role,
    this.avatarUrl,
    this.referralCode = 'CLEAN2000',
    this.referralCredits = 0,
    this.jobTitle,
  });

  final String id;
  final String fullName;
  final String phone;
  final UserRole role;
  final String? avatarUrl;
  final String referralCode;
  final int referralCredits;
  final String? jobTitle;

  String get firstName => fullName.trim().isEmpty ? '' : fullName.trim().split(' ').first;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final pro = json['proProfile'] as Map<String, dynamic>?;
    return AppUser(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      role: UserRoleX.fromApi(json['role'] as String?),
      avatarUrl: json['avatarUrl'] as String?,
      referralCode: (json['referralCode'] ?? '') as String,
      referralCredits: (json['referralCredits'] as num?)?.toInt() ?? 0,
      jobTitle: pro?['companyName'] as String?,
    );
  }
}

class ServiceCategory {
  const ServiceCategory({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.large,
    this.accentTertiary = false,
    this.id,
    this.iconKey,
  });

  final String? id;
  final String name;
  final String subtitle;
  final IconData icon;
  final String? iconKey;
  final bool large;
  final bool accentTertiary;

  factory ServiceCategory.fromApi(
    Map<String, dynamic> json, {
    bool large = false,
    bool accentTertiary = false,
  }) =>
      ServiceCategory(
        id: (json['id'] ?? json['_id'])?.toString(),
        name: (json['name'] ?? '') as String,
        subtitle: ((json['description'] ?? json['slug'] ?? '') as String),
        icon: ApiMappers.icon(json['icon'] as String?),
        iconKey: json['icon'] as String?,
        large: large,
        accentTertiary: accentTertiary,
      );
}

enum BookingStatus { enCours, planifie, termine, annule }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
        BookingStatus.enCours => 'En cours',
        BookingStatus.planifie => 'Planifié',
        BookingStatus.termine => 'Terminé',
        BookingStatus.annule => 'Annulé',
      };
}

class Booking {
  const Booking({
    this.id,
    required this.title,
    required this.icon,
    required this.dateLabel,
    required this.status,
    required this.progress,
    required this.progressLabel,
  });

  final String? id;
  final String title;
  final IconData icon;
  final String dateLabel;
  final BookingStatus status;
  final double progress;
  final String progressLabel;

  factory Booking.fromApi(Map<String, dynamic> json) {
    final status = ApiMappers.bookingStatus(json['status'] as String?);
    final progress = status == BookingStatus.enCours
        ? 0.65
        : status == BookingStatus.termine
            ? 1.0
            : 0.0;
    return Booking(
      id: (json['id'] ?? json['_id'])?.toString(),
      title: (json['serviceName'] ?? 'Réservation') as String,
      icon: ApiMappers.icon(json['icon'] as String?),
      dateLabel: ApiMappers.formatDateTime(json['scheduledAt']),
      status: status,
      progress: progress,
      progressLabel: status == BookingStatus.enCours
          ? 'Intervention en cours'
          : status.label,
    );
  }
}

enum QuoteStatus { enAttente, contreProposition, enAttenteReponse }

extension QuoteStatusX on QuoteStatus {
  String get label => switch (this) {
        QuoteStatus.enAttente => 'En attente',
        QuoteStatus.contreProposition => 'Contre-proposition',
        QuoteStatus.enAttenteReponse => 'En attente de réponse',
      };
}

class Quote {
  const Quote({
    this.id,
    required this.reference,
    required this.title,
    required this.clientName,
    required this.timeAgo,
    required this.icon,
    required this.iconColor,
    required this.status,
    required this.priceLabel,
    required this.amount,
    required this.location,
    required this.dateLabel,
    this.clientMessage,
  });

  final String? id;
  final String reference;
  final String title;
  final String clientName;
  final String timeAgo;
  final IconData icon;
  final Color iconColor;
  final QuoteStatus status;
  final String priceLabel;
  final int amount;
  final String location;
  final String dateLabel;
  final String? clientMessage;

  factory Quote.fromApi(Map<String, dynamic> json) {
    final status = ApiMappers.quoteStatus(json['status'] as String?);
    final amount = (json['agreedPrice'] ??
            json['proEstimate'] ??
            json['requestedBudget'] ??
            0) as num;
    final messages = json['messages'] as List? ?? const [];
    final lastMsg = messages.isNotEmpty
        ? Map<String, dynamic>.from(messages.last as Map)
        : null;
    return Quote(
      id: (json['id'] ?? json['_id'])?.toString(),
      reference: (json['reference'] ?? '') as String,
      title: (json['serviceName'] ?? 'Devis') as String,
      clientName: (json['clientName'] ?? json['proName'] ?? 'Client') as String,
      timeAgo: ApiMappers.timeAgo(json['updatedAt'] ?? json['createdAt']),
      icon: Symbols.request_quote,
      iconColor: AppColors.primary,
      status: status,
      priceLabel: '${amount.toInt()} F',
      amount: amount.toInt(),
      location: (json['location'] ?? '—') as String,
      dateLabel: ApiMappers.formatDate(json['scheduledDate']),
      clientMessage: lastMsg?['message'] as String?,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.author,
    required this.text,
    required this.time,
    required this.fromMe,
  });

  final String author;
  final String text;
  final String time;
  final bool fromMe;
}

enum InvoiceStatus { payee, enAttente }

class Invoice {
  const Invoice({
    this.id,
    required this.reference,
    required this.service,
    required this.dateLabel,
    required this.amount,
    required this.status,
    this.recurring = false,
    required this.icon,
  });

  final String? id;
  final String reference;
  final String service;
  final String dateLabel;
  final int amount;
  final InvoiceStatus status;
  final bool recurring;
  final IconData icon;

  factory Invoice.fromApi(Map<String, dynamic> json) => Invoice(
        id: (json['id'] ?? json['_id'])?.toString(),
        reference: (json['reference'] ?? '') as String,
        service: (json['title'] ?? 'Facture') as String,
        dateLabel: ApiMappers.formatDate(json['issuedAt']),
        amount: ((json['total'] ?? 0) as num).toInt(),
        status: ApiMappers.invoiceStatus(json['status'] as String?),
        recurring: (json['recurringCycle'] as String?)?.isNotEmpty == true,
        icon: Symbols.receipt_long,
      );
}

class AppNotification {
  const AppNotification({
    this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.icon,
    required this.iconColor,
    this.read = false,
  });

  final String? id;
  final String title;
  final String body;
  final String timeLabel;
  final IconData icon;
  final Color iconColor;
  final bool read;

  factory AppNotification.fromApi(Map<String, dynamic> json) => AppNotification(
        id: (json['id'] ?? json['_id'])?.toString(),
        title: (json['title'] ?? '') as String,
        body: (json['body'] ?? '') as String,
        timeLabel: ApiMappers.timeAgo(json['createdAt']),
        icon: ApiMappers.notificationIcon(json['type'] as String?),
        iconColor: ApiMappers.notificationColor(json['type'] as String?),
        read: json['isRead'] == true,
      );
}

class ProStat {
  const ProStat({
    required this.label,
    required this.value,
    required this.icon,
    this.badge,
    this.badgeTertiary = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? badge;
  final bool badgeTertiary;
}

enum InterventionSlotType { residentiel, bureaux, vitres, urgent, regulier, libre, pause }

class Intervention {
  const Intervention({
    this.id,
    required this.time,
    required this.title,
    required this.type,
    this.client,
    this.address,
    this.status,
    this.mediaUrls = const [],
  });

  final String? id;
  final String time;
  final String title;
  final InterventionSlotType type;
  final String? client;
  final String? address;
  final String? status;
  final List<String> mediaUrls;

  factory Intervention.fromApi(Map<String, dynamic> json) {
    final scheduled = ApiMappers.formatDateTime(json['scheduledAt']);
    final timePart = scheduled.contains('·')
        ? scheduled.split('·').last.trim()
        : scheduled;
    return Intervention(
      id: (json['id'] ?? json['_id'])?.toString(),
      time: timePart,
      title: (json['serviceName'] ?? 'Intervention') as String,
      type: ApiMappers.interventionType(json['serviceName'] as String?),
      client: json['proName'] as String?,
      address: (json['destination'] as Map?)?['address'] as String?,
      status: json['status'] as String?,
      mediaUrls: (json['mediaUrls'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

class TimelineStep {
  const TimelineStep({
    required this.title,
    this.subtitle,
    required this.state,
    this.progress,
  });

  final String title;
  final String? subtitle;
  final TimelineState state;
  final double? progress;
}

enum TimelineState { done, active, future }
