import 'package:flutter/material.dart';

class Budget {
  final int id;
  final int residenceId;
  final int syndicId;
  final double totalBudget;
  final double spentAmount;
  final double remainingAmount;
  final double spentPercentage;
  final int year;
  final String status; // normal, warning, over_budget
  final DateTime createdAt;
  final DateTime updatedAt;

  Budget({
    required this.id,
    required this.residenceId,
    required this.syndicId,
    required this.totalBudget,
    required this.spentAmount,
    required this.remainingAmount,
    required this.spentPercentage,
    required this.year,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      residenceId: json['residence_id'] is int ? json['residence_id'] as int : int.tryParse('${json['residence_id']}') ?? 0,
      syndicId: json['syndic_id'] is int ? json['syndic_id'] as int : int.tryParse('${json['syndic_id']}') ?? 0,
      totalBudget: (json['total_budget'] is num) ? (json['total_budget'] as num).toDouble() : double.tryParse('${json['total_budget']}') ?? 0.0,
      spentAmount: (json['spent_amount'] is num) ? (json['spent_amount'] as num).toDouble() : double.tryParse('${json['spent_amount']}') ?? 0.0,
      remainingAmount: (json['remaining_amount'] is num) ? (json['remaining_amount'] as num).toDouble() : double.tryParse('${json['remaining_amount']}') ?? 0.0,
      spentPercentage: (json['spent_percentage'] is num) ? (json['spent_percentage'] as num).toDouble() : double.tryParse('${json['spent_percentage']}') ?? 0.0,
      year: json['year'] is int ? json['year'] as int : int.tryParse('${json['year']}') ?? DateTime.now().year,
      status: (json['status'] ?? 'normal').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'residence_id': residenceId,
      'syndic_id': syndicId,
      'total_budget': totalBudget,
      'spent_amount': spentAmount,
      'remaining_amount': remainingAmount,
      'spent_percentage': spentPercentage,
      'year': year,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper methods for calculations
  bool get isWarning => spentPercentage >= 80.0 && spentPercentage < 100.0;
  bool get isOverBudget => spentPercentage >= 100.0;
  bool get isNormal => spentPercentage < 80.0;

  String get statusDisplayName {
    switch (status) {
      case 'warning':
        return 'Attention';
      case 'over_budget':
        return 'Dépassé';
      default:
        return 'Normal';
    }
  }

  Color get statusColor {
    switch (status) {
      case 'warning':
        return const Color(0xFFF59E0B);
      case 'over_budget':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF10B981);
    }
  }
}

class BudgetOverview {
  final Budget? currentBudget;
  final double totalCollected;
  final double totalExpected;
  final int totalResidents;
  final int paidResidents;
  final double collectionRate;
  final List<MonthlyStats> monthlyStats;
  final List<TopResident> topResidents;

  BudgetOverview({
    this.currentBudget,
    required this.totalCollected,
    required this.totalExpected,
    required this.totalResidents,
    required this.paidResidents,
    required this.collectionRate,
    required this.monthlyStats,
    required this.topResidents,
  });

  factory BudgetOverview.fromJson(Map<String, dynamic> json) {
    // Try different possible field names for each property
    double totalCollected = 0.0;
    if (json['total_collected'] is num) {
      totalCollected = (json['total_collected'] as num).toDouble();
    } else if (json['collected_amount'] is num) {
      totalCollected = (json['collected_amount'] as num).toDouble();
    } else if (json['collected'] is num) {
      totalCollected = (json['collected'] as num).toDouble();
    } else if (json['payments_total'] is num) {
      totalCollected = (json['payments_total'] as num).toDouble();
    }

    double totalExpected = 0.0;
    if (json['total_expected'] is num) {
      totalExpected = (json['total_expected'] as num).toDouble();
    } else if (json['expected_amount'] is num) {
      totalExpected = (json['expected_amount'] as num).toDouble();
    } else if (json['expected'] is num) {
      totalExpected = (json['expected'] as num).toDouble();
    } else if (json['budget_total'] is num) {
      totalExpected = (json['budget_total'] as num).toDouble();
    }

    int paidResidents = 0;
    if (json['paid_residents'] is int) {
      paidResidents = json['paid_residents'] as int;
    } else if (json['residents_paid'] is int) {
      paidResidents = json['residents_paid'] as int;
    } else if (json['paid_count'] is int) {
      paidResidents = json['paid_count'] as int;
    }

    int totalResidents = 0;
    if (json['total_residents'] is int) {
      totalResidents = json['total_residents'] as int;
    } else if (json['residents_total'] is int) {
      totalResidents = json['residents_total'] as int;
    } else if (json['total_count'] is int) {
      totalResidents = json['total_count'] as int;
    }

    double collectionRate = 0.0;
    if (json['collection_rate'] is num) {
      collectionRate = (json['collection_rate'] as num).toDouble();
    } else if (totalExpected > 0) {
      collectionRate = (totalCollected / totalExpected) * 100;
    }

    // Try different possible field names for current budget
    Budget? currentBudget;
    if (json['current_budget'] != null) {
      currentBudget = Budget.fromJson(json['current_budget']);
    } else if (json['budget'] != null) {
      currentBudget = Budget.fromJson(json['budget']);
    } else if (json['data'] != null && json['data']['budget'] != null) {
      currentBudget = Budget.fromJson(json['data']['budget']);
    }

    return BudgetOverview(
      currentBudget: currentBudget,
      totalCollected: totalCollected,
      totalExpected: totalExpected,
      totalResidents: totalResidents,
      paidResidents: paidResidents,
      collectionRate: collectionRate,
      monthlyStats: (json['monthly_stats'] as List? ?? [])
          .map((e) => MonthlyStats.fromJson(e as Map<String, dynamic>))
          .toList(),
      topResidents: (json['top_residents'] as List? ?? [])
          .map((e) => TopResident.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MonthlyStats {
  final String month;
  final double collected;
  final double expected;
  final double percentage;

  MonthlyStats({
    required this.month,
    required this.collected,
    required this.expected,
    required this.percentage,
  });

  factory MonthlyStats.fromJson(Map<String, dynamic> json) {
    return MonthlyStats(
      month: (json['month'] ?? '').toString(),
      collected: (json['collected'] is num) ? (json['collected'] as num).toDouble() : 0.0,
      expected: (json['expected'] is num) ? (json['expected'] as num).toDouble() : 0.0,
      percentage: (json['percentage'] is num) ? (json['percentage'] as num).toDouble() : 0.0,
    );
  }
}

class TopResident {
  final int id;
  final String name;
  final double totalPaid;
  final int paymentCount;
  final String lastPaymentDate;

  TopResident({
    required this.id,
    required this.name,
    required this.totalPaid,
    required this.paymentCount,
    required this.lastPaymentDate,
  });

  factory TopResident.fromJson(Map<String, dynamic> json) {
    return TopResident(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      totalPaid: (json['total_paid'] is num) ? (json['total_paid'] as num).toDouble() : 0.0,
      paymentCount: json['payment_count'] is int ? json['payment_count'] as int : 0,
      lastPaymentDate: (json['last_payment_date'] ?? '').toString(),
    );
  }
}

class PaymentNotification {
  final int id;
  final int paymentId;
  final int syndicId;
  final String residentName;
  final double amount;
  final String month;
  final String status;
  final bool isRead;
  final DateTime createdAt;

  PaymentNotification({
    required this.id,
    required this.paymentId,
    required this.syndicId,
    required this.residentName,
    required this.amount,
    required this.month,
    required this.status,
    required this.isRead,
    required this.createdAt,
  });

  factory PaymentNotification.fromJson(Map<String, dynamic> json) {
    // Try different possible field names for amount
    double amount = 0.0;
    if (json['amount'] is num) {
      amount = (json['amount'] as num).toDouble();
    } else if (json['payment_amount'] is num) {
      amount = (json['payment_amount'] as num).toDouble();
    } else if (json['total_amount'] is num) {
      amount = (json['total_amount'] as num).toDouble();
    } else if (json['value'] is num) {
      amount = (json['value'] as num).toDouble();
    } else {
      amount = double.tryParse('${json['amount'] ?? json['payment_amount'] ?? json['total_amount'] ?? json['value'] ?? 0}') ?? 0.0;
    }

    // Try different possible field names for resident name
    String residentName = '';
    if (json['resident_name'] != null) {
      residentName = json['resident_name'].toString();
    } else if (json['user_name'] != null) {
      residentName = json['user_name'].toString();
    } else if (json['name'] != null) {
      residentName = json['name'].toString();
    } else if (json['resident'] != null && json['resident'] is Map) {
      final resident = json['resident'] as Map<String, dynamic>;
      residentName = (resident['name'] ?? resident['user_name'] ?? '').toString();
    }

    return PaymentNotification(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      paymentId: json['payment_id'] is int ? json['payment_id'] as int : int.tryParse('${json['payment_id']}') ?? 0,
      syndicId: json['syndic_id'] is int ? json['syndic_id'] as int : int.tryParse('${json['syndic_id']}') ?? 0,
      residentName: residentName,
      amount: amount,
      month: (json['month'] ?? json['payment_month'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      isRead: (json['is_read'] ?? false) as bool,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
