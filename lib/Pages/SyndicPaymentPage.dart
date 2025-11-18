import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/payment_service.dart';
import '../components/api_service.dart';
import '../models/payment.dart';

class SyndicPaymentPage extends StatefulWidget {
  const SyndicPaymentPage({Key? key}) : super(key: key);

  @override
  State<SyndicPaymentPage> createState() => _SyndicPaymentPageState();
}

class _SyndicPaymentPageState extends State<SyndicPaymentPage> {
  final PaymentService _service = PaymentService();
  List<Payment> _items = [];
  PaymentStatistics? _stats;
  bool _loading = true;
  String _filter = 'all';
  String _month = '';

  @override
  void initState() {
    super.initState();
    _month = '';
    _load();
  }

  Future<void> _load() async {
    try {
      setState(() => _loading = true);
      final prefs = await SharedPreferences.getInstance();
      var residenceId = prefs.getInt('residence_id') ?? 0;
      if (residenceId <= 0) {
        // Try to refresh profile to persist residence_id via ApiService
        try {
          final api = ApiService();
          final profile = await api.getUserProfile();
          final rid = profile['residence_id'] ?? profile['residence']?['id'];
          if (rid != null) {
            final parsed = rid is int ? rid : int.tryParse('$rid');
            if (parsed != null) {
              await prefs.setInt('residence_id', parsed);
              residenceId = parsed;
            }
          }
        } catch (_) {}
      }
      if (residenceId > 0) {
        try {
          final data = await _service.getResidencePayments(residenceId, month: _month.isEmpty ? null : _month);
          setState(() {
            _items = (data['payments'] as List<Payment>);
            _stats = data['statistics'] as PaymentStatistics?;
          });
        } catch (e) {
          // Endpoint not found -> fallback: aggregate from residents' user payments
          await _loadByAggregatingResidentsPayments(residenceId);
        }
      }
    } catch (err) {
      _snack('Erreur: $err', true);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadByAggregatingResidentsPayments(int residenceId) async {
    try {
      final api = ApiService();
      final residents = await api.getResidentsForSyndic();
      // Expect resident id field can be 'id' or nested user id
      final ids = residents
          .map((r) => r['id'] ?? r['user_id'] ?? r['user']?['id'])
          .where((v) => v != null)
          .map((v) => v is int ? v : int.tryParse('$v'))
          .whereType<int>()
          .toList();

      final futures = ids.map((uid) async {
        try {
          final list = await _service.getUserPayments(uid);
          return list;
        } catch (_) {
          return <Payment>[];
        }
      }).toList();

      final lists = await Future.wait(futures);
      var all = <Payment>[];
      for (final l in lists) {
        all.addAll(l);
      }
      // Fallback aggregation is built from residents of the same residence,
      // so include all aggregated payments without extra residence filtering.
      // Apply month filter if set
      if (_month.isNotEmpty) {
        all = all.where((p) => p.month == _month).toList();
      }

      setState(() {
        _items = all;
        _stats = _computeStats(all);
      });
    } catch (e) {
      _snack('Fallback erreur: $e', true);
      setState(() {
        _items = [];
        _stats = _computeStats(const <Payment>[]);
      });
    }
  }

  PaymentStatistics _computeStats(List<Payment> payments) {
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

  List<Payment> get _filtered {
    var f = _items;
    if (_filter != 'all') f = f.where((p) => p.status == _filter).toList();
    if (_month.isNotEmpty) f = f.where((p) => p.month == _month).toList();
    return f;
  }

  Future<void> _update(Payment p, String status) async {
    try {
      setState(() => _loading = true);
      await _service.updatePaymentStatus(
        id: p.id,
        status: status,
        transactionId: status == 'paid' ? 'txn_${DateTime.now().millisecondsSinceEpoch}' : null,
        paymentMethod: status == 'paid' ? (p.paymentMethod ?? 'card') : null,
        notes: status == 'failed' ? 'Marqué par le syndic' : null,
      );
      _snack('Statut mis à jour');
      _load();
    } catch (err) {
      _snack('Erreur: $err', true);
    } finally {
      setState(() => _loading = false);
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
        title: const Text('Paiements des Résidents', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22, color: Color(0xFF1E293B))),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh, color: Color(0xFF1E293B)), onPressed: _load)],
      ),
      body: Column(children: [
        if (_stats != null) _statsView(),
        _filters(),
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
        )
      ]),
    );
  }

  Widget _statsView() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        Row(children: [
          Expanded(child: _stat('Total Collecté', _stats!.formattedTotalAmount, Icons.monetization_on_outlined, const Color(0xFF10B981))),
          const SizedBox(width: 12),
          Expanded(child: _stat('Payés', '${_stats!.paidPayments}', Icons.check_circle_outline, const Color(0xFF10B981))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _stat('En Attente', '${_stats!.pendingPayments}', Icons.schedule_outlined, const Color(0xFFF59E0B))),
          const SizedBox(width: 12),
          Expanded(child: _stat('Échoués', '${_stats!.failedPayments}', Icons.error_outline, const Color(0xFFEF4444))),
        ])
      ]),
    );
  }

  Widget _stat(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 20)),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        ]),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _filters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _chip('Tous', 'all'), const SizedBox(width: 8), _chip('Payés', 'paid'), const SizedBox(width: 8), _chip('En attente', 'pending'), const SizedBox(width: 8), _chip('Échoués', 'failed'),
          ]),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _month,
          decoration: InputDecoration(labelText: 'Mois', prefixIcon: const Icon(Icons.calendar_month_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          items: _months(),
          onChanged: (v) => setState(() => _month = v ?? ''),
        )
      ]),
    );
  }

  List<DropdownMenuItem<String>> _months() {
    final now = DateTime.now();
    final list = <String>[''];
    for (int i = 0; i < 7; i++) {
      final d = DateTime(now.year, now.month - i, 1);
      list.add('${d.year}-${d.month.toString().padLeft(2, '0')}');
    }
    return list.map((m) => DropdownMenuItem(value: m, child: Text(m.isEmpty ? 'Tous les mois' : m))).toList();
    }

  Widget _chip(String label, String value) {
    final sel = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: sel ? const Color(0xFF3B82F6) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? const Color(0xFF3B82F6) : Colors.grey.shade300), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))]),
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
        Text('Les paiements des résidents apparaîtront ici', style: TextStyle(color: Colors.grey.shade500)),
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
            Text(p.user?.name ?? 'Résident', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            Text(p.formattedMonth, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
        ],
        if (p.status == 'pending') ...[
          const SizedBox(height: 16), const Divider(height: 1), const SizedBox(height: 16),
          Row(children: [
            Expanded(child: ElevatedButton.icon(onPressed: () => _update(p, 'paid'), icon: const Icon(Icons.check, size: 16), label: const Text('Marquer Payé'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(onPressed: () => _update(p, 'failed'), icon: const Icon(Icons.close, size: 16), label: const Text('Marquer Échoué'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white))),
          ])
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
}


