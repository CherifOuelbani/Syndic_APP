class Payment {
  final int id;
  final int userId;
  final int residenceId;
  final double amount;
  final String formattedAmount;
  final String month;
  final String formattedMonth;
  final String status; // pending, paid, failed
  final String? paymentMethod;
  final String? transactionId;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PaymentUser? user;
  final PaymentResidence? residence;

  Payment({
    required this.id,
    required this.userId,
    required this.residenceId,
    required this.amount,
    required this.formattedAmount,
    required this.month,
    required this.formattedMonth,
    required this.status,
    this.paymentMethod,
    this.transactionId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.residence,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse('${json['user_id']}') ?? 0,
      residenceId: json['residence_id'] is int ? json['residence_id'] as int : int.tryParse('${json['residence_id']}') ?? 0,
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : double.tryParse('${json['amount']}') ?? 0.0,
      formattedAmount: (json['formatted_amount'] ?? '').toString(),
      month: (json['month'] ?? '').toString(),
      formattedMonth: (json['formatted_month'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      paymentMethod: json['payment_method']?.toString(),
      transactionId: json['transaction_id']?.toString(),
      notes: json['notes']?.toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
      user: json['user'] is Map<String, dynamic> ? PaymentUser.fromJson(json['user'] as Map<String, dynamic>) : null,
      residence: json['residence'] is Map<String, dynamic> ? PaymentResidence.fromJson(json['residence'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'residence_id': residenceId,
      'amount': amount,
      'formatted_amount': formattedAmount,
      'month': month,
      'formatted_month': formattedMonth,
      'status': status,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'user': user?.toJson(),
      'residence': residence?.toJson(),
    };
  }
}

class PaymentUser {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;

  PaymentUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  factory PaymentUser.fromJson(Map<String, dynamic> json) {
    return PaymentUser(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
    };
  }
}

class PaymentResidence {
  final int id;
  final String nom;
  final String codeResidence;
  final String adress;

  PaymentResidence({
    required this.id,
    required this.nom,
    required this.codeResidence,
    required this.adress,
  });

  factory PaymentResidence.fromJson(Map<String, dynamic> json) {
    return PaymentResidence(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      nom: (json['nom'] ?? '').toString(),
      codeResidence: (json['code_residence'] ?? '').toString(),
      adress: (json['adress'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'code_residence': codeResidence,
      'adress': adress,
    };
  }
}

class PaymentStatistics {
  final int totalPayments;
  final int paidPayments;
  final int pendingPayments;
  final int failedPayments;
  final double totalAmount;
  final String formattedTotalAmount;

  PaymentStatistics({
    required this.totalPayments,
    required this.paidPayments,
    required this.pendingPayments,
    required this.failedPayments,
    required this.totalAmount,
    required this.formattedTotalAmount,
  });

  factory PaymentStatistics.fromJson(Map<String, dynamic> json) {
    return PaymentStatistics(
      totalPayments: (json['total_payments'] ?? 0) as int,
      paidPayments: (json['paid_payments'] ?? 0) as int,
      pendingPayments: (json['pending_payments'] ?? 0) as int,
      failedPayments: (json['failed_payments'] ?? 0) as int,
      totalAmount: (json['total_amount'] is num) ? (json['total_amount'] as num).toDouble() : double.tryParse('${json['total_amount']}') ?? 0.0,
      formattedTotalAmount: (json['formatted_total_amount'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_payments': totalPayments,
      'paid_payments': paidPayments,
      'pending_payments': pendingPayments,
      'failed_payments': failedPayments,
      'total_amount': totalAmount,
      'formatted_total_amount': formattedTotalAmount,
    };
  }
}

class PaymentEligibility {
  final bool canPay;
  final String month;
  final int userId;

  PaymentEligibility({
    required this.canPay,
    required this.month,
    required this.userId,
  });

  factory PaymentEligibility.fromJson(Map<String, dynamic> json) {
    return PaymentEligibility(
      canPay: (json['can_pay'] ?? false) as bool,
      month: (json['month'] ?? '').toString(),
      userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse('${json['user_id']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'can_pay': canPay,
      'month': month,
      'user_id': userId,
    };
  }
}
