import 'person.dart';
import 'currency.dart';

class Debt {
  final int id;
  final String description;
  final double amount;
  final double amountPaid;
  final Currency currency;
  final Person person;
  final bool isGiven;
  final String paymentStatus;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final bool isOverdue;
  final String? recurringType;
  final int? recurringInterval;
  final bool isActive;
  final List<Payment> transactions;

  Debt({
    required this.id,
    required this.description,
    required this.amount,
    required this.amountPaid,
    required this.currency,
    required this.person,
    required this.isGiven,
    required this.paymentStatus,
    this.startDate,
    this.endDate,
    required this.createdAt,
    required this.isOverdue,
    this.recurringType,
    this.recurringInterval,
    this.isActive = true,
    this.transactions = const [],
  });

  double get remainingAmount => amount - amountPaid;
  double get progressPercent =>
      amount > 0 ? (amountPaid / amount * 100).clamp(0, 100) : 0;
  bool get isFullyPaid => paymentStatus == 'fully_paid';
  bool get isPartiallyPaid => paymentStatus == 'partially_paid';

  factory Debt.fromJson(Map<String, dynamic> json) {
    // Handle nested or flat currency data
    Currency currency;
    if (json['currency'] != null && json['currency'] is Map) {
      currency = Currency.fromJson(json['currency']);
    } else {
      currency = Currency(
        id: json['currency_id'] ?? 1,
        code: json['currency_code'] ?? 'INR',
        symbol: json['currency_symbol'] ?? '₹',
        name: 'Currency',
      );
    }

    // Handle nested or flat person data
    Person person;
    if (json['person'] != null && json['person'] is Map) {
      person = Person.fromJson(json['person']);
    } else {
      person = Person(
        id: json['person_id'] ?? 0,
        name: json['person_name'] ?? 'Unknown',
      );
    }

    // Parse transactions if available
    List<Payment> transactions = [];
    if (json['transactions'] != null && json['transactions'] is List) {
      transactions = (json['transactions'] as List)
          .map((t) => Payment.fromJson(t))
          .toList();
    }

    // Parse dates safely
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return null;
      }
    }

    // Determine isGiven
    bool isGiven =
        json['isGiven'] == true ||
        json['is_given'] == true ||
        json['type'] == 'lent';

    // Determine if overdue
    bool isOverdue = json['isOverdue'] == true;
    DateTime? endDate = parseDate(json['endDate'] ?? json['end_date']);
    if (!isOverdue &&
        endDate != null &&
        json['paymentStatus'] != 'fully_paid') {
      isOverdue = DateTime.now().isAfter(endDate);
    }

    return Debt(
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      amountPaid:
          double.tryParse(
            (json['amountPaid'] ?? json['amount_paid'] ?? '0').toString(),
          ) ??
          0,
      currency: currency,
      person: person,
      isGiven: isGiven,
      paymentStatus:
          json['paymentStatus'] ?? json['payment_status'] ?? 'not_paid',
      startDate: parseDate(json['startDate'] ?? json['start_date']),
      endDate: endDate,
      createdAt:
          parseDate(json['createdAt'] ?? json['created_at']) ?? DateTime.now(),
      isOverdue: isOverdue,
      recurringType: json['recurringType'],
      recurringInterval: json['recurringInterval'],
      isActive: json['isActive'] != false,
      transactions: transactions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'amountPaid': amountPaid,
      'currency': currency.toJson(),
      'person': person.toJson(),
      'isGiven': isGiven,
      'paymentStatus': paymentStatus,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isOverdue': isOverdue,
      'recurringType': recurringType,
      'recurringInterval': recurringInterval,
      'isActive': isActive,
    };
  }
}

class Payment {
  final int id;
  final double amount;
  final DateTime paymentDate;
  final String? notes;

  Payment({
    required this.id,
    required this.amount,
    required this.paymentDate,
    this.notes,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      try {
        return DateTime.parse(value.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return Payment(
      id: json['id'] ?? 0,
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      paymentDate: parseDate(
        json['payment_date'] ?? json['paymentDate'] ?? json['createdAt'],
      ),
      notes: json['notes'],
    );
  }
}
