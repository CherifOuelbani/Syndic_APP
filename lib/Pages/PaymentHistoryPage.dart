import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/payment_service.dart';
import '../models/payment.dart';
import '../components/api_service.dart';

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({Key? key}) : super(key: key);

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  final PaymentService _service = PaymentService();
  List<Payment> _items = [];
  bool _loading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      setState(() => _loading = true);
      final prefs = await SharedPreferences.getInstance();
      var userId = prefs.getInt('user_id') ?? 0;

      if (userId == 0) {
        // Fallback: fetch profile to get user id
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
        final d = await _service.getUserPayments(userId);
        setState(() => _items = d);
      } else {
        setState(() => _items = []);
      }
    } catch (err) {
      _snack('Erreur: $err', true);
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Payment> get _filtered {
    switch (_filter) {
      case 'paid':
        return _items.where((p) => p.status == 'paid').toList();
      case 'pending':
        return _items.where((p) => p.status == 'pending').toList();
      case 'failed':
        return _items.where((p) => p.status == 'failed').toList();
      default:
        return _items;
    }
  }

  void _snack(String m, [bool err = false]) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: err ? Colors.red : Colors.green));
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
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 2))]),
          child: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B)), onPressed: () => Navigator.pop(context)),
        ),
        title: const Text('Historique des Paiements', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22, color: Color(0xFF1E293B))),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh, color: Color(0xFF1E293B)), onPressed: _load)],
      ),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _chip('Tous', 'all'), const SizedBox(width: 8), _chip('Payés', 'paid'), const SizedBox(width: 8), _chip('En attente', 'pending'), const SizedBox(width: 8), _chip('Échoués', 'failed'),
            ]),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _filtered.isEmpty
                  ? _empty()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => _card(_filtered[i]),
                    ),
        ),
      ]),
    );
  }

  Widget _chip(String label, String value) {
    final sel = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFF3B82F6) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sel ? const Color(0xFF3B82F6) : Colors.grey.shade300),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: Text(label, style: TextStyle(color: sel ? Colors.white : const Color(0xFF64748B), fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(50)), child: Icon(Icons.payment_outlined, size: 48, color: Colors.grey.shade400)),
        const SizedBox(height: 16),
        Text('Aucun paiement trouvé', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text('Vos paiements apparaîtront ici', style: TextStyle(color: Colors.grey.shade500)),
      ]),
    );
  }

  Widget _card(Payment p) {
    final color = p.status == 'paid' ? const Color(0xFF10B981) : p.status == 'pending' ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);
    final icon = p.status == 'paid' ? Icons.check_circle_outline : p.status == 'pending' ? Icons.schedule_outlined : Icons.error_outline;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.formattedMonth, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            Text('Créé le ${_d(p.createdAt)}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(p.formattedAmount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Text(_t(p.status), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color))),
          ])
        ]),
        if ((p.paymentMethod ?? '').isNotEmpty || (p.transactionId ?? '').isNotEmpty) ...[
          const SizedBox(height: 16), const Divider(height: 1), const SizedBox(height: 16),
          Row(children: [
            if ((p.paymentMethod ?? '').isNotEmpty) Expanded(child: _info('Méthode', p.paymentMethod!, Icons.credit_card_outlined)),
            if ((p.transactionId ?? '').isNotEmpty) ...[
              if ((p.paymentMethod ?? '').isNotEmpty) const SizedBox(width: 16),
              Expanded(child: _info('Transaction', p.transactionId!, Icons.receipt_outlined)),
            ]
          ])
        ],
        if ((p.notes ?? '').isNotEmpty) ...[
          const SizedBox(height: 16), const Divider(height: 1), const SizedBox(height: 16), _info('Notes', p.notes!, Icons.note_outlined)
        ]
      ]),
    );
  }

  Widget _info(String label, String value, IconData icon) {
    return Row(children: [
      Icon(icon, size: 16, color: const Color(0xFF64748B)),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B), fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
      ]))
    ]);
  }

  String _t(String s) => s == 'paid' ? 'Payé' : s == 'pending' ? 'En attente' : s == 'failed' ? 'Échoué' : s;
  String _d(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}


