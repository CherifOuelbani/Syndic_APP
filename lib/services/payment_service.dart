import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../components/api_service.dart';
import '../models/payment.dart';

class PaymentService {
  PaymentService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static String get baseUrl => ApiService.baseUrl;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Payment> createPayment({
    required double amount,
    required String month,
    String? paymentMethod,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/payments'),
      headers: await _headers(),
      body: jsonEncode({
        'amount': amount,
        'month': month,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        'notify_syndic': true, // Flag to notify syndic
      }),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 201 && decoded['success'] == true) {
      return Payment.fromJson(decoded['data']);
    }
    throw Exception(decoded['message'] ?? 'Failed to create payment');
  }

  // Create Stripe PaymentIntent and (optionally) customer ephemeral key
  // Expected backend response variants supported:
  // { client_secret, ephemeral_key, customer_id, publishable_key }
  // or nested under data: {}
  Future<Map<String, dynamic>> createStripePaymentIntent({
    required int amountCents,
    required String currency,
    String? month,
  }) async {
    final uri = Uri.parse('$baseUrl/payments/stripe/intent');
    final res = await _client.post(
      uri,
      headers: await _headers(),
      body: jsonEncode({
        'amount': amountCents,
        'currency': currency,
        if (month != null) 'month': month,
      }),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      Map<String, dynamic> root;
      if (decoded is Map<String, dynamic>) {
        root = decoded;
      } else {
        return {};
      }
      final data = (root['data'] is Map<String, dynamic>) ? root['data'] as Map<String, dynamic> : root;
      return {
        'client_secret': data['client_secret'] ?? data['payment_intent_client_secret'],
        'ephemeral_key': data['ephemeral_key'] ?? data['customer_ephemeral_key_secret'],
        'customer_id': data['customer_id'] ?? data['customer'],
        'publishable_key': data['publishable_key'],
      }..removeWhere((k, v) => v == null);
    }
    throw Exception(decoded is Map && decoded['message'] != null ? decoded['message'] : 'Failed to create Stripe intent');
  }

  Future<Payment> getPayment(int id) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/payments/$id'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200 && decoded['success'] == true) {
      return Payment.fromJson(decoded['data']);
    }
    throw Exception(decoded['message'] ?? 'Failed to get payment');
  }

  Future<List<Payment>> getUserPayments(int userId) async {
    print('=== FETCHING USER PAYMENTS ===');
    print('User ID: $userId');
    print('URL: $baseUrl/payments/user/$userId');
    
    final res = await _client.get(
      Uri.parse('$baseUrl/payments/user/$userId'),
      headers: await _headers(),
    );
    
    print('Response status: ${res.statusCode}');
    print('Response body: ${res.body}');
    
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200) {
      List<Payment> payments = [];
      
      // Try different response structures
      if (decoded['success'] == true && decoded['data'] is List) {
        final list = (decoded['data'] as List);
        payments = list.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      } else if (decoded['data'] is List) {
        final list = (decoded['data'] as List);
        payments = list.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      } else if (decoded is List) {
        payments = decoded.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      } else if (decoded['payments'] is List) {
        final list = (decoded['payments'] as List);
        payments = list.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      }
      
      print('Parsed ${payments.length} payments');
      return payments;
    }
    throw Exception(decoded['message'] ?? 'Failed to get user payments');
  }

  Future<Map<String, dynamic>> getResidencePayments(int residenceId, {String? month}) async {
    final headers = await _headers();
    dynamic decoded;
    http.Response res;

    // Build primary URI with optional month filter
    final primary = Uri.parse('$baseUrl/payments/residence/$residenceId${month != null && month.isNotEmpty ? '?month=$month' : ''}');
    try {
      res = await _client.get(primary, headers: headers);
      decoded = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final paymentsList = _extractPaymentsList(decoded);
        final stats = _extractStatistics(decoded) ?? _computeStatistics(paymentsList);
        return {
          'payments': paymentsList,
          'statistics': stats,
        };
      }
    } catch (_) {}

    // Try alternative endpoints commonly used
    final alternatives = <Uri>[
      Uri.parse('$baseUrl/syndic/residences/$residenceId/payments${month != null && month.isNotEmpty ? '?month=$month' : ''}'),
      Uri.parse('$baseUrl/residences/$residenceId/payments${month != null && month.isNotEmpty ? '?month=$month' : ''}'),
      Uri.parse('$baseUrl/payments?residence_id=$residenceId${month != null && month.isNotEmpty ? '&month=$month' : ''}'),
    ];
    for (final uri in alternatives) {
      try {
        res = await _client.get(uri, headers: headers);
        decoded = jsonDecode(res.body);
        if (res.statusCode == 200) {
          final paymentsList = _extractPaymentsList(decoded);
          final stats = _extractStatistics(decoded) ?? _computeStatistics(paymentsList);
          return {
            'payments': paymentsList,
            'statistics': stats,
          };
        }
      } catch (_) {
        continue;
      }
    }

    final message = (decoded is Map && decoded['message'] != null)
        ? decoded['message']
        : 'Failed to get residence payments';
    throw Exception(message);
  }

  List<Payment> _extractPaymentsList(dynamic decoded) {
    if (decoded is List) {
      return decoded.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (decoded is Map<String, dynamic>) {
      if (decoded['data'] is List) {
        return (decoded['data'] as List).map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (decoded['data'] is Map<String, dynamic> && (decoded['data']['data'] is List)) {
        return (decoded['data']['data'] as List).map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (decoded['payments'] is List) {
        return (decoded['payments'] as List).map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList();
      }
    }
    return <Payment>[];
  }

  PaymentStatistics? _extractStatistics(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final s = decoded['statistics'] ?? decoded['data']?['statistics'];
      if (s is Map<String, dynamic>) {
        return PaymentStatistics.fromJson(s);
      }
    }
    return null;
  }

  PaymentStatistics _computeStatistics(List<Payment> payments) {
    int total = payments.length;
    int paid = payments.where((p) => p.status == 'paid').length;
    int pending = payments.where((p) => p.status == 'pending').length;
    int failed = payments.where((p) => p.status == 'failed').length;
    double sum = payments.where((p) => p.status == 'paid').fold(0.0, (a, b) => a + b.amount);
    return PaymentStatistics(
      totalPayments: total,
      paidPayments: paid,
      pendingPayments: pending,
      failedPayments: failed,
      totalAmount: sum,
      formattedTotalAmount: '${sum.toStringAsFixed(2)} TND',
    );
  }

  Future<Payment> updatePaymentStatus({
    required int id,
    required String status,
    String? transactionId,
    String? paymentMethod,
    String? notes,
  }) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/payments/$id/status'),
      headers: await _headers(),
      body: jsonEncode({
        'status': status,
        if (transactionId != null) 'transaction_id': transactionId,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
      }),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200 && decoded['success'] == true) {
      return Payment.fromJson(decoded['data']);
    }
    throw Exception(decoded['message'] ?? 'Failed to update payment');
  }

  Future<PaymentStatistics> getStatistics() async {
    final res = await _client.get(
      Uri.parse('$baseUrl/payments/statistics'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200 && decoded['success'] == true) {
      return PaymentStatistics.fromJson(decoded['data']);
    }
    throw Exception(decoded['message'] ?? 'Failed to get statistics');
  }

  Future<PaymentEligibility> checkEligibility(String month) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/payments/eligibility/$month'),
      headers: await _headers(),
    );
    final decoded = jsonDecode(res.body);
    if (res.statusCode == 200 && decoded['success'] == true) {
      return PaymentEligibility.fromJson(decoded['data']);
    }
    throw Exception(decoded['message'] ?? 'Failed to check eligibility');
  }

  String currentMonth() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }
}


