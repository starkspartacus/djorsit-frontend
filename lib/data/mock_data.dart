import 'package:material_symbols_icons/symbols.dart';

import '../app/theme/app_colors.dart';
import 'models.dart';

/// Données de démonstration (mock) reproduisant la maquette.
class MockData {
  MockData._();

  static const AppUser client = AppUser(
    id: 'u_client',
    fullName: 'Moussa Koné',
    phone: '+225 01 23 45 67 89',
    role: UserRole.client,
    referralCode: 'CLEAN2000',
    referralCredits: 4000,
  );

  static const AppUser pro = AppUser(
    id: 'u_pro',
    fullName: 'Alex Rivera',
    phone: '+225 07 88 99 00 11',
    role: UserRole.pro,
    jobTitle: 'Intervenant Principal',
  );

  static const List<ServiceCategory> categories = [
    ServiceCategory(
      name: 'Lavage Auto',
      subtitle: 'Expertise DjorsiT',
      icon: Symbols.directions_car,
      large: true,
    ),
    ServiceCategory(
      name: 'Nettoyage Maison',
      subtitle: '',
      icon: Symbols.chair,
      large: false,
      accentTertiary: true,
    ),
    ServiceCategory(
      name: 'Entretien Bureau',
      subtitle: '',
      icon: Symbols.desk,
      large: false,
    ),
  ];

  static const List<Booking> bookings = [
    Booking(
      title: 'Lavage Complet SUV',
      icon: Symbols.directions_car,
      dateLabel: "Aujourd'hui, 14:30",
      status: BookingStatus.enCours,
      progress: 0.45,
      progressLabel: 'Équipe DjorsiT en route',
    ),
    Booking(
      title: 'Nettoyage Villa Cocody',
      icon: Symbols.cleaning_services,
      dateLabel: 'Demain, 09:00',
      status: BookingStatus.planifie,
      progress: 0,
      progressLabel: 'Intervention planifiée',
    ),
  ];

  static const List<Quote> quotes = [
    Quote(
      reference: '#4092',
      title: 'Nettoyage complet - Appartement T3',
      clientName: 'Mme. Sophie Laurent',
      timeAgo: 'Il y a 2h',
      icon: Symbols.cleaning_services,
      iconColor: AppColors.primary,
      status: QuoteStatus.enAttente,
      priceLabel: 'Budget proposé',
      amount: 185000,
      location: 'Cocody, Abidjan',
      dateLabel: '14 Oct. 2024',
    ),
    Quote(
      reference: '#4088',
      title: 'Lavage de vitres - Villa',
      clientName: 'Jean-Luc Martin',
      timeAgo: 'Hier',
      icon: Symbols.window,
      iconColor: AppColors.tertiary,
      status: QuoteStatus.contreProposition,
      priceLabel: 'Proposition client',
      amount: 240000,
      location: 'Riviera, Abidjan',
      dateLabel: '18 Oct. 2024',
      clientMessage:
          "Bonjour, votre tarif initial de 280 000 F est un peu élevé pour mon budget. Seriez-vous d'accord pour 240 000 F si j'ajoute un contrat mensuel ?",
    ),
    Quote(
      reference: '#4075',
      title: 'Nettoyage après déménagement',
      clientName: 'Sarl Immobilier CI',
      timeAgo: 'Il y a 3 jours',
      icon: Symbols.home_repair_service,
      iconColor: AppColors.secondary,
      status: QuoteStatus.enAttenteReponse,
      priceLabel: 'Votre estimation',
      amount: 450000,
      location: 'Plateau, Abidjan',
      dateLabel: '22 Oct. 2024',
    ),
  ];

  static const List<ChatMessage> negotiation = [
    ChatMessage(
      author: 'DjorsiT Pro',
      text:
          'Bonjour Moussa, suite à votre demande, voici notre devis initial. Il inclut le nettoyage complet des 4 pièces, le traitement des vitres et le lessivage des sols extérieurs.',
      time: "Aujourd'hui, 09:30",
      fromMe: false,
    ),
    ChatMessage(
      author: 'Vous',
      text:
          "Bonjour, merci pour l'estimation. Étant donné que les sols extérieurs ont été faits récemment, est-il possible de faire un effort à 100 000 F CFA sans cette prestation ?",
      time: "Aujourd'hui, 10:15",
      fromMe: true,
    ),
    ChatMessage(
      author: 'DjorsiT Pro',
      text:
          "Je comprends. En retirant le lessivage extérieur, nous pouvons descendre à 110 000 F CFA. C'est notre meilleur tarif pour garantir la qualité sur les autres prestations.",
      time: "Aujourd'hui, 10:42",
      fromMe: false,
    ),
  ];

  static const List<Invoice> invoices = [
    Invoice(
      reference: 'INV-2024-001',
      service: 'Nettoyage Complet',
      dateLabel: 'Payée le 12 Octobre 2024',
      amount: 110000,
      status: InvoiceStatus.payee,
      icon: Symbols.cleaning_services,
    ),
    Invoice(
      reference: 'INV-2024-014',
      service: 'Entretien de Bureau',
      dateLabel: 'Payée le 28 Septembre 2024',
      amount: 85000,
      status: InvoiceStatus.payee,
      recurring: true,
      icon: Symbols.desk,
    ),
    Invoice(
      reference: 'INV-2024-025',
      service: 'Lavage de Vitres HP',
      dateLabel: 'Payée le 15 Septembre 2024',
      amount: 45000,
      status: InvoiceStatus.payee,
      icon: Symbols.window,
    ),
  ];

  static const List<AppNotification> notifications = [
    AppNotification(
      title: 'Nouvelle promotion',
      body:
          "Profitez de -20% sur votre prochain nettoyage de printemps. Offre valable jusqu'à la fin de la semaine.",
      timeLabel: 'Il y a 10 min',
      icon: Symbols.local_offer,
      iconColor: AppColors.primary,
    ),
    AppNotification(
      title: 'Rappel : Nettoyage demain à 10:30',
      body:
          "Votre intervenant, Thomas, sera là pour l'entretien hebdomadaire de votre domicile.",
      timeLabel: 'Il y a 2 heures',
      icon: Symbols.schedule,
      iconColor: AppColors.tertiary,
    ),
    AppNotification(
      title: 'Votre devis est prêt',
      body:
          "Le devis pour le nettoyage approfondi post-travaux est disponible dans votre espace client.",
      timeLabel: 'Hier, 15:42',
      icon: Symbols.receipt_long,
      iconColor: AppColors.secondary,
      read: true,
    ),
  ];

  static const List<ProStat> proStats = [
    ProStat(
      label: "Tâches aujourd'hui",
      value: '8 / 10',
      icon: Symbols.task_alt,
      badge: '+2 prévu',
    ),
    ProStat(
      label: 'Revenus cette semaine',
      value: '1 240 000 F',
      icon: Symbols.payments,
      badge: '+12%',
      badgeTertiary: true,
    ),
  ];

  static const List<Intervention> proInterventions = [
    Intervention(
      time: '08:30',
      title: 'Mme Catherine Dubois',
      type: InterventionSlotType.residentiel,
      address: '12 Rue de la Paix, Cocody',
    ),
    Intervention(
      time: '11:00',
      title: "Cabinet d'Avocats Meyer",
      type: InterventionSlotType.bureaux,
      address: '45 Boulevard Lagunaire, Plateau',
    ),
    Intervention(
      time: '14:30',
      title: 'M. Jean-Luc Girard',
      type: InterventionSlotType.vitres,
      address: '89 Avenue Victor Hugo, Marcory',
    ),
  ];

  static const List<Intervention> planning = [
    Intervention(
      time: '09:00',
      title: 'Nettoyage Résidentiel - Villa Jade',
      type: InterventionSlotType.residentiel,
      client: 'Mme. Durand',
      address: '12 Rue de la Paix, Cocody',
    ),
    Intervention(
      time: '11:30',
      title: 'Créneau disponible',
      type: InterventionSlotType.libre,
    ),
    Intervention(
      time: '14:00',
      title: 'Entretien de Bureaux - Tech Hub',
      type: InterventionSlotType.urgent,
      client: 'TechSolutions SARL',
      address: 'Quartier de la Défense, Plateau',
    ),
    Intervention(
      time: '16:30',
      title: 'Pause de fin de journée',
      type: InterventionSlotType.pause,
    ),
    Intervention(
      time: '17:00',
      title: 'Repassage à domicile',
      type: InterventionSlotType.regulier,
      address: '5 Bis Avenue des Champs, Marcory',
    ),
  ];

  static const List<TimelineStep> interventionTimeline = [
    TimelineStep(
      title: 'Expert en route',
      subtitle: 'Arrivé sur place à 10:15',
      state: TimelineState.done,
    ),
    TimelineStep(
      title: 'Intervention en cours',
      state: TimelineState.active,
      progress: 0.65,
    ),
    TimelineStep(
      title: 'Terminé',
      state: TimelineState.future,
    ),
  ];
}
