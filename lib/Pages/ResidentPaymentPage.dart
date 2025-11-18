import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/payment_service.dart';
import '../models/payment.dart';
import 'PaymentHistoryPage.dart';
import '../components/api_service.dart';
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;

class ResidentPaymentPage extends StatefulWidget {
  const ResidentPaymentPage({Key? key}) : super(key: key);

  @override
  State<ResidentPaymentPage> createState() => _ResidentPaymentPageState();
}

class _ResidentPaymentPageState extends State<ResidentPaymentPage> {
  final PaymentService _service = PaymentService();
  final TextEditingController _amountCtrl = TextEditingController();
  String _month = '';
  String _method = 'card';
  bool _loading = false;
  bool _eligible = false;
  List<Payment> _recent = [];

  @override
  void initState() {
    super.initState();
    _month = _service.currentMonth();
    _checkEligibility();
    _loadRecent();
  }

  Future<void> _checkEligibility() async {
    try {
      setState(() => _loading = true);
      final e = await _service.checkEligibility(_month);
      setState(() => _eligible = e.canPay);
    } catch (err) {
      _snack('Erreur: $err', true);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadRecent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var userId = prefs.getInt('user_id') ?? 0;
      if (userId == 0) {
        try {
          final api = ApiService();
          final profile = await api.getUserProfile();
          final fetchedId = int.tryParse('${profile['id']}') ?? 0;
          if (fetchedId > 0) {
            userId = fetchedId;
            await prefs.setInt('user_id', userId);
          }
        } catch (_) {}
      }
      if (userId > 0) {
        final items = await _service.getUserPayments(userId);
        setState(() => _recent = items.take(5).toList());
      } else {
        setState(() => _recent = []);
      }
    } catch (_) {}
  }

  Future<void> _createPayment() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      _snack('Montant invalide', true);
      return;
    }
    try {
      setState(() => _loading = true);

      // 1) Create PaymentIntent on backend (amount in cents)
      final intent = await _service.createStripePaymentIntent(
        amountCents: (amount * 100).round(),
        currency: 'usd',
        month: _month,
      );
      final clientSecret = intent['client_secret']?.toString();
      if (clientSecret == null || clientSecret.isEmpty) {
        throw Exception('Stripe client_secret manquant');
      }

      // 2) Init PaymentSheet (if publishable_key is returned, app should have been initialized earlier)
      await stripe.Stripe.instance.initPaymentSheet(
        paymentSheetParameters: stripe.SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Residence',
        ),
      );

      // 3) Present payment sheet
      await stripe.Stripe.instance.presentPaymentSheet();

      // 4) Confirm on backend by creating local payment record
      final created = await _service.createPayment(
        amount: amount,
        month: _month,
        paymentMethod: 'card',
      );

      _amountCtrl.clear();
      _snack('Paiement effectué (${created.formattedAmount})');
      _checkEligibility();
      _loadRecent();
      _showDetails(created);
    } on stripe.StripeException catch (e) {
      _snack(
        'Paiement annulé: ${e.error.localizedMessage ?? e.error.message}',
        true,
      );
    } catch (err) {
      _snack('Erreur: $err', true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showDetails(Payment p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Paiement créé'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Montant: ${p.formattedAmount}'),
            Text('Mois: ${p.formattedMonth}'),
            Text('Statut: ${_statusText(p.status)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _statusText(String s) => s == 'paid'
      ? 'Payé'
      : s == 'pending'
      ? 'En attente'
      : s == 'failed'
      ? 'Échoué'
      : s;

  void _snack(String m, [bool err = false]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m),
        backgroundColor: err ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF1E293B),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Paiement Syndic',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentHistoryPage()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.payment_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paiement ${_month}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _eligible
                              ? 'Vous pouvez effectuer un paiement'
                              : 'Paiement non disponible',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_eligible)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nouveau Paiement',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Montant (TND)',
                        prefixIcon: const Icon(Icons.monetization_on_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _method,
                      items: const [
                        DropdownMenuItem(
                          value: 'card',
                          child: Text('Carte bancaire'),
                        ),
                        DropdownMenuItem(
                          value: 'paypal',
                          child: Text('PayPal'),
                        ),
                        DropdownMenuItem(
                          value: 'bank_transfer',
                          child: Text('Virement bancaire'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _method = v ?? 'card'),
                      decoration: InputDecoration(
                        labelText: 'Méthode de paiement',
                        prefixIcon: const Icon(Icons.credit_card_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _createPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Créer le Paiement',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange.shade600),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Vous ne pouvez pas effectuer de paiement pour ce mois.',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            if (_recent.isNotEmpty) ...[
              const Text(
                'Paiements Récents',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 12),
              ..._recent.map(_tile).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tile(Payment p) {
    final color = p.status == 'paid'
        ? const Color(0xFF10B981)
        : p.status == 'pending'
        ? const Color(0xFFF59E0B)
        : const Color(0xFFEF4444);
    final icon = p.status == 'paid'
        ? Icons.check_circle_outline
        : p.status == 'pending'
        ? Icons.schedule_outlined
        : Icons.error_outline;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.formattedMonth,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.formattedAmount,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusText(p.status),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }
}
