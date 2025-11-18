import 'package:flutter/material.dart';
import 'package:flutter_application_1/Pages/PrestatairesPage.dart';
import 'package:flutter_application_1/Pages/ResidentsPage.dart';
import 'package:flutter_application_1/Pages/SyndicPaymentPage.dart';
import 'package:flutter_application_1/Pages/reclamations_page.dart';
import 'package:flutter_application_1/Pages/AjouterAnnoncePage.dart';
import 'package:flutter_application_1/Pages/BudgetDashboardPage.dart';
import 'package:flutter_application_1/models/budget.dart';
import 'package:flutter_application_1/components/custom_nav_bar.dart';
import 'package:flutter_application_1/components/api_service.dart';
import 'package:flutter_application_1/services/payment_service.dart';
import 'package:flutter_application_1/models/payment.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/Pages/ResidenceManagementPage.dart';

class HomePageSyndic extends StatefulWidget {
  const HomePageSyndic({Key? key}) : super(key: key);

  @override
  State<HomePageSyndic> createState() => _HomePageSyndicState();
}

class _HomePageSyndicState extends State<HomePageSyndic> {
  String _userName = "Bonjour";
  bool _isLoading = true;
  bool _loadingCounts = true;
  int _countReclamations = 0;
  int _countPayments = 0;
  int _countResidents = 0;
  int _countPrestataires = 0;
  int _unreadNotifications = 0;
  final ApiService _api = ApiService();
  final PaymentService _payments = PaymentService();

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadGestionCounts();
  }

  Future<void> _loadUserName() async {
    try {
      final api = ApiService();
      final userProfile = await api.getUserProfile();

      if (mounted) {
        setState(() {
          _userName = userProfile['name']?.toString() ?? "Bonjour";
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user name: $e');
      if (mounted) {
        setState(() {
          _userName = "Bonjour";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadGestionCounts() async {
    setState(() {
      _loadingCounts = true;
    });
    try {
      final Future<Map<String, dynamic>> fRecs = _api
          .getReclamations()
          .catchError((_) => <String, dynamic>{});
      final Future<List<Map<String, dynamic>>> fPrestataires = _api
          .getPrestataires()
          .catchError((_) => <Map<String, dynamic>>[]);
      final Future<List<Map<String, dynamic>>> fResidents = _api
          .getResidentsForSyndic()
          .catchError((_) => <Map<String, dynamic>>[]);

      // Determine residence_id for syndic payments
      final prefs = await SharedPreferences.getInstance();
      var residenceId = prefs.getInt('residence_id') ?? 0;
      if (residenceId <= 0) {
        try {
          final profile = await _api.getUserProfile();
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

      final Future<dynamic> fPayments = () async {
        if (residenceId > 0) {
          try {
            final data = await _payments.getResidencePayments(residenceId);
            return data;
          } catch (_) {
            // Fallback: aggregate from residents user payments
            final residents = await fResidents;
            final ids = residents
                .map((r) => r['id'] ?? r['user_id'] ?? r['user']?['id'])
                .where((v) => v != null)
                .map((v) => v is int ? v : int.tryParse('$v'))
                .whereType<int>()
                .toList();
            final lists = await Future.wait(
              ids.map((uid) async {
                try {
                  return await _payments.getUserPayments(uid);
                } catch (_) {
                  return <Payment>[];
                }
              }),
            );
            var all = lists.expand((e) => e).toList();
            return {'payments': all, 'statistics': null};
          }
        }
        return {'payments': <Payment>[], 'statistics': null};
      }();

      final Future<List<Map<String, dynamic>>> fNotifications = _api
          .getPaymentNotifications()
          .catchError((_) => <Map<String, dynamic>>[]);

      final results = await Future.wait([
        fRecs,
        fPrestataires,
        fResidents,
        fPayments,
        fNotifications,
      ]);

      // Reclamations
      int recCount = 0;
      final rec = results[0];
      if (rec is Map<String, dynamic>) {
        if (rec['data'] is List)
          recCount = (rec['data'] as List).length;
        else if (rec['data'] is Map<String, dynamic> &&
            rec['data']['reclamations'] is List)
          recCount = (rec['data']['reclamations'] as List).length;
        else if (rec['reclamations'] is List)
          recCount = (rec['reclamations'] as List).length;
        else if (rec['data'] is Map<String, dynamic> &&
            rec['data']['data'] is List)
          recCount = (rec['data']['data'] as List).length;
      } else if (rec is List) {
        recCount = rec.length;
      }

      // Prestataires
      int presCount = 0;
      final pres = results[1];
      if (pres is List) presCount = pres.length;

      // Residents
      int resCount = 0;
      final resi = results[2];
      if (resi is List) resCount = resi.length;

      // Payments
      int payCount = 0;
      final pay = results[3];
      if (pay is Map<String, dynamic> && pay['payments'] is List) {
        payCount = (pay['payments'] as List).length;
      }

      // Notifications
      int unreadCount = 0;
      final notifications = results[4];
      if (notifications is List) {
        unreadCount = notifications
            .where((n) => !(n['is_read'] ?? false))
            .length;
      }

      if (!mounted) return;
      setState(() {
        _countReclamations = recCount;
        _countPrestataires = presCount;
        _countResidents = resCount;
        _countPayments = payCount;
        _unreadNotifications = unreadCount;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _countReclamations = 0;
        _countPrestataires = 0;
        _countResidents = 0;
        _countPayments = 0;
        _unreadNotifications = 0;
      });
    } finally {
      if (mounted) setState(() => _loadingCounts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      bottomNavigationBar: const CustomNavBar(currentIndex: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Modern Header Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF667EEA).withOpacity(0.3),
                        spreadRadius: 0,
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              spreadRadius: 0,
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: const Icon(
                            Icons.admin_panel_settings_outlined,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLoading ? "Bonjour..." : "Bonjour, $_userName",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Bienvenue dans votre espace syndic",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _showNotificationsSheet,
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            if (_unreadNotifications > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                    minHeight: 20,
                                  ),
                                  child: Text(
                                    '$_unreadNotifications',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Urgent Items Alert (if any)
                const SizedBox(height: 20),

                // Quick Actions Section
                const Text(
                  "Actions rapides",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),
                _buildQuickActions(context),
                const SizedBox(height: 32),

                // Dashboard Title and Main Cards
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Gestion",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: Color(0xFF64748B),
                          ),
                          SizedBox(width: 6),
                          Text(
                            "Octobre, 2025",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Dashboard Cards Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  childAspectRatio: 0.85,
                  children: [
                    _buildModernDashboardCard(
                      context: context,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                      ),
                      icon: Icons.assignment_outlined,
                      count: _loadingCounts ? "-" : "$_countReclamations",
                      label: "Réclamations",
                      subtitle: "En attente",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReclamationsPage(),
                          ),
                        );
                      },
                    ),
                    _buildModernDashboardCard(
                      context: context,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                      ),
                      icon: Icons.payments_outlined,
                      count: _loadingCounts ? "-" : "$_countPayments",
                      label: "Paiements",
                      subtitle: "Ce mois",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SyndicPaymentPage(),
                          ),
                        );
                      },
                    ),
                    _buildModernDashboardCard(
                      context: context,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      icon: Icons.groups_outlined,
                      count: _loadingCounts ? "-" : "$_countResidents",
                      label: "Résidents",
                      subtitle: "Actifs",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ResidentsPage(),
                          ),
                        );
                      },
                    ),
                    _buildModernDashboardCard(
                      context: context,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                      ),
                      icon: Icons.handshake_outlined,
                      count: _loadingCounts ? "-" : "$_countPrestataires",
                      label: "Prestataires",
                      subtitle: "Partenaires",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrestatairesPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Recent Activity Section
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet() async {
    try {
      final raw = await _api.getPaymentNotifications();
      final items = raw.map((n) => PaymentNotification.fromJson(n)).toList();
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notifications Récentes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('Aucune notification')),
                    )
                  else
                    SizedBox(
                      height: 400,
                      child: ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _buildNotificationItem(items[i]),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur de chargement des notifications'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildNotificationItem(PaymentNotification notification) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notification.isRead ? const Color(0xFFF8FAFC) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: notification.isRead ? const Color(0xFFE2E8F0) : const Color(0xFF3B82F6),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.payment,
              color: Color(0xFF10B981),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Paiement reçu de ${notification.residentName}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  '${notification.amount.toStringAsFixed(0)} TND - ${notification.month}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          if (!notification.isRead)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModernDashboardCard({
    required BuildContext context,
    required Gradient gradient,
    required IconData icon,
    required String count,
    required String label,
    required String subtitle,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.3),
              spreadRadius: 0,
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white.withOpacity(0.1), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white.withOpacity(0.7),
                    size: 20,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                "Nouvelle annonce",
                Icons.campaign_outlined,
                const Color(0xFF8B5CF6),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AjouterAnnoncePage()),
                ),
              ),
            ),

            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                "Budget & Finances",
                Icons.account_balance_wallet_outlined,
                const Color(0xFF10B981),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BudgetDashboardPage(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                "Gestion résidence",
                Icons.apartment_outlined,
                const Color(0xFFF59E0B),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResidenceManagementPage(),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const SizedBox(width: 12),
            const Expanded(child: SizedBox()), // Empty space
            const SizedBox(width: 12),
            const Expanded(child: SizedBox()), // Empty space
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 0,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 0,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildFinancialMetric(
                  "Budget disponible",
                  "6,000 TND",
                  "60% restant",
                  const Color(0xFF10B981),
                  Icons.account_balance_wallet_outlined,
                ),
              ),
              Container(width: 1, height: 60, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: _buildFinancialMetric(
                  "Collecté ce mois",
                  "1,500 TND",
                  "75% des cotisations",
                  const Color(0xFF3B82F6),
                  Icons.trending_up_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetDashboardPage()),
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pie_chart_outline,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Voir le budget détaillé",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialMetric(
    String title,
    String value,
    String subtitle,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    final List<Map<String, dynamic>> activities = [
      {
        "title": "Nouvelle réclamation",
        "subtitle": "Ascenseur en panne - Bloc A",
        "time": "Il y a 2h",
        "icon": Icons.assignment_late_outlined,
        "color": const Color(0xFFEF4444),
      },
      {
        "title": "Paiement reçu",
        "subtitle": "Ahmed Ben Ali - 250 TND",
        "time": "Il y a 4h",
        "icon": Icons.payment_outlined,
        "color": const Color(0xFF10B981),
      },
      {
        "title": "Intervention programmée",
        "subtitle": "Nettoyage hall d'entrée",
        "time": "Hier",
        "icon": Icons.build_outlined,
        "color": const Color(0xFF3B82F6),
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: activities.asMap().entries.map((entry) {
          final int index = entry.key;
          final Map<String, dynamic> activity = entry.value;
          final bool isLast = index == activities.length - 1;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: !isLast
                  ? const Border(
                      bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activity["color"].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    activity["icon"],
                    color: activity["color"],
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity["title"],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activity["subtitle"],
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  activity["time"],
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
