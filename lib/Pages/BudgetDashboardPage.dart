import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/api_service.dart';
import 'package:flutter_application_1/models/budget.dart';
import 'package:flutter_application_1/models/payment.dart';
import 'package:flutter_application_1/components/custom_nav_bar.dart';
import 'package:flutter_application_1/services/payment_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BudgetDashboardPage extends StatefulWidget {
  const BudgetDashboardPage({Key? key}) : super(key: key);

  @override
  State<BudgetDashboardPage> createState() => _BudgetDashboardPageState();
}

class _BudgetDashboardPageState extends State<BudgetDashboardPage> {
  final ApiService _api = ApiService();
  bool _loading = true;
  BudgetOverview? _overview;
  List<PaymentNotification> _notifications = [];
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final futures = await Future.wait([
        _api.getBudgetOverview(year: _selectedYear),
        _api.getPaymentNotifications(),
      ]);

      final overviewData = futures[0] as Map<String, dynamic>;
      final notificationsData = futures[1] as List<Map<String, dynamic>>;

      // Debug: Print overview data to see structure
      print('=== BUDGET OVERVIEW DEBUG ===');
      print('Overview data: $overviewData');
      
      setState(() {
        _overview = BudgetOverview.fromJson(overviewData);
        _notifications = notificationsData
            .map((n) => PaymentNotification.fromJson(n))
            .toList();
      });
      
      // Debug: Print notification data to see structure
      print('=== NOTIFICATION DEBUG ===');
      for (int i = 0; i < notificationsData.length; i++) {
        print('Notification $i: ${notificationsData[i]}');
      }
      
      // Debug: Print parsed overview values
      print('=== PARSED OVERVIEW VALUES ===');
      print('Total Collected: ${_overview!.totalCollected}');
      print('Total Expected: ${_overview!.totalExpected}');
      print('Paid Residents: ${_overview!.paidResidents}');
      print('Total Residents: ${_overview!.totalResidents}');
      print('Collection Rate: ${_overview!.collectionRate}');
      
      // If we got zeros, try to calculate real data from payments
      if (_overview!.totalCollected == 0 && _overview!.paidResidents == 0) {
        print('=== CALCULATING REAL DATA FROM PAYMENTS ===');
        await _calculateRealDataFromPayments();
      }
    } catch (e) {
      print('Error loading budget data: $e');
      _showSnackBar('Erreur lors du chargement des données', true);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _calculateRealDataFromPayments() async {
    try {
      // Get residents for counting
      final residents = await _api.getResidentsForSyndic();
      print('=== RESIDENTS DEBUG ===');
      print('Found ${residents.length} residents');
      for (int i = 0; i < residents.length; i++) {
        print('Resident $i: ${residents[i]}');
      }
      
      // Get residence ID from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final residenceId = prefs.getInt('residence_id') ?? 0;
      print('Residence ID: $residenceId');
      
      if (residenceId == 0) {
        print('No residence ID found, cannot fetch payments');
        return;
      }
      
      final PaymentService paymentService = PaymentService();
      
      double totalCollected = 0.0;
      int paidResidents = 0;
      Map<String, double> monthlyPayments = {};
      Map<String, int> residentPaymentCounts = {};
      Map<String, double> residentTotals = {};
      
      try {
        print('Fetching residence payments...');
        final residencePaymentsData = await paymentService.getResidencePayments(residenceId);
        final residencePayments = residencePaymentsData['payments'] as List<Payment>;
        print('Found ${residencePayments.length} residence payments');
        
        // Group payments by resident
        Map<int, List<Payment>> paymentsByResident = {};
        for (final payment in residencePayments) {
          final userId = payment.userId;
          if (!paymentsByResident.containsKey(userId)) {
            paymentsByResident[userId] = [];
          }
          paymentsByResident[userId]!.add(payment);
        }
        
        print('Payments grouped by resident: ${paymentsByResident.keys.toList()}');
        
        // Process each resident's payments
        for (final resident in residents) {
          final residentId = (resident['id'] is int) ? resident['id'] as int : int.tryParse('${resident['id']}') ?? 0;
          print('Processing resident: ${resident['name']} (ID: $residentId)');
          
          if (residentId != 0 && paymentsByResident.containsKey(residentId)) {
            final userPayments = paymentsByResident[residentId]!;
            print('Found ${userPayments.length} payments for resident $residentId');
            
            if (userPayments.isNotEmpty) {
              paidResidents++;
              double residentTotal = 0.0;
              
              for (final payment in userPayments) {
                print('Processing payment: ${payment.amount} TND for month ${payment.month}');
                totalCollected += payment.amount;
                residentTotal += payment.amount;
                
                // Track monthly payments
                if (monthlyPayments.containsKey(payment.month)) {
                  monthlyPayments[payment.month] = monthlyPayments[payment.month]! + payment.amount;
                } else {
                  monthlyPayments[payment.month] = payment.amount;
                }
              }
              
              residentPaymentCounts[resident['name'] ?? 'Unknown'] = userPayments.length;
              residentTotals[resident['name'] ?? 'Unknown'] = residentTotal;
              print('Resident ${resident['name']} total: $residentTotal TND');
            } else {
              print('No payments found for resident $residentId');
            }
          } else {
            print('No payments found for resident $residentId (not in paymentsByResident)');
          }
        }
      } catch (e) {
        print('Error fetching residence payments: $e');
        // Fallback: try individual user payments (might fail due to permissions)
        print('Trying fallback method...');
        for (final resident in residents) {
          final residentId = (resident['id'] is int) ? resident['id'] as int : int.tryParse('${resident['id']}') ?? 0;
          print('Processing resident: $resident');
          print('Resident ID: $residentId');
          
          if (residentId != 0) {
            try {
              print('Fetching payments for resident $residentId...');
              final userPayments = await paymentService.getUserPayments(residentId);
              print('Found ${userPayments.length} payments for resident $residentId');
              
              if (userPayments.isNotEmpty) {
                paidResidents++;
                double residentTotal = 0.0;
                
                for (final payment in userPayments) {
                  print('Processing payment: ${payment.amount} TND for month ${payment.month}');
                  totalCollected += payment.amount;
                  residentTotal += payment.amount;
                  
                  // Track monthly payments
                  if (monthlyPayments.containsKey(payment.month)) {
                    monthlyPayments[payment.month] = monthlyPayments[payment.month]! + payment.amount;
                  } else {
                    monthlyPayments[payment.month] = payment.amount;
                  }
                }
                
                residentPaymentCounts[resident['name'] ?? 'Unknown'] = userPayments.length;
                residentTotals[resident['name'] ?? 'Unknown'] = residentTotal;
                print('Resident ${resident['name']} total: $residentTotal TND');
              } else {
                print('No payments found for resident $residentId');
              }
            } catch (e) {
              print('Error fetching payments for resident $residentId: $e');
            }
          } else {
            print('Invalid resident ID: $residentId');
          }
        }
      }
      
      // Calculate collection rate
      double collectionRate = 0.0;
      if (residents.length > 0) {
        collectionRate = (paidResidents / residents.length) * 100;
      }
      
      // Create monthly stats
      List<MonthlyStats> monthlyStats = monthlyPayments.entries.map((entry) {
        return MonthlyStats(
          month: entry.key,
          collected: entry.value,
          expected: entry.value, // Assume expected equals collected for now
          percentage: 100.0,
        );
      }).toList();
      
      // Create top residents
      List<TopResident> topResidents = residentTotals.entries.map((entry) {
        return TopResident(
          id: 0, // Placeholder ID
          name: entry.key,
          totalPaid: entry.value,
          paymentCount: residentPaymentCounts[entry.key] ?? 0,
          lastPaymentDate: 'Récent', // Simplified for now
        );
      }).toList();
      
      // Sort by total paid
      topResidents.sort((a, b) => b.totalPaid.compareTo(a.totalPaid));
      
      print('=== CALCULATED REAL DATA ===');
      print('Total Collected: $totalCollected');
      print('Paid Residents: $paidResidents');
      print('Total Residents: ${residents.length}');
      print('Collection Rate: $collectionRate');
      
      setState(() {
        _overview = BudgetOverview(
          currentBudget: _overview?.currentBudget,
          totalCollected: totalCollected,
          totalExpected: totalCollected, // Use collected as expected for now
          totalResidents: residents.length,
          paidResidents: paidResidents,
          collectionRate: collectionRate,
          monthlyStats: monthlyStats,
          topResidents: topResidents,
        );
      });
    } catch (e) {
      print('Error calculating real data from payments: $e');
    }
  }

  void _showSnackBar(String message, [bool isError = false]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      bottomNavigationBar: const CustomNavBar(currentIndex: 1),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        _buildYearSelector(),
                        const SizedBox(height: 20),
                        if (_overview != null) ...[
                          _buildBudgetOverview(),
                          const SizedBox(height: 20),
                          _buildCollectionStats(),
                          const SizedBox(height: 20),
                          _buildMonthlyChart(),
                          const SizedBox(height: 20),
                          _buildTopResidents(),
                        ] else
                          _buildNoBudgetCard(),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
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
            icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Text(
            'Budget & Finances',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Color(0xFF1E293B)),
          onPressed: _showNotificationsSheet,
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF3B82F6)),
          onPressed: _showCreateBudgetDialog,
        ),
      ],
    );
  }

  Widget _buildYearSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, color: Color(0xFF64748B), size: 20),
          const SizedBox(width: 12),
          const Text('Année:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 12),
          DropdownButton<int>(
            value: _selectedYear,
            items: List.generate(5, (index) {
              final year = DateTime.now().year - index;
              return DropdownMenuItem(
                value: year,
                child: Text('$year'),
              );
            }),
            onChanged: (year) {
              if (year != null) {
                setState(() => _selectedYear = year);
                _loadData();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetOverview() {
    final budget = _overview!.currentBudget;
    if (budget == null) return _buildNoBudgetCard();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            budget.statusColor,
            budget.statusColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: budget.statusColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Budget ${budget.year}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      budget.statusDisplayName,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${budget.spentPercentage.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildBudgetMetric(
                  'Total Budget',
                  '${budget.totalBudget.toStringAsFixed(0)} TND',
                  Colors.white,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
              Expanded(
                child: _buildBudgetMetric(
                  'Dépensé',
                  '${budget.spentAmount.toStringAsFixed(0)} TND',
                  Colors.white,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
              Expanded(
                child: _buildBudgetMetric(
                  'Restant',
                  '${budget.remainingAmount.toStringAsFixed(0)} TND',
                  Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildCollectionStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            'Collecte des Paiements',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Collecté',
                  '${_overview!.totalCollected.toStringAsFixed(0)} TND',
                  const Color(0xFF10B981),
                  Icons.trending_up,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Attendu',
                  '${_overview!.totalExpected.toStringAsFixed(0)} TND',
                  const Color(0xFF3B82F6),
                  Icons.track_changes,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Résidents Payés',
                  '${_overview!.paidResidents}/${_overview!.totalResidents}',
                  const Color(0xFF8B5CF6),
                  Icons.people,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Taux de Collecte',
                  '${_overview!.collectionRate.toStringAsFixed(1)}%',
                  const Color(0xFFF59E0B),
                  Icons.percent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart() {
    if (_overview!.monthlyStats.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            'Statistiques Mensuelles',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          ..._overview!.monthlyStats.take(6).map((stat) => _buildMonthlyStat(stat)),
        ],
      ),
    );
  }

  Widget _buildMonthlyStat(MonthlyStats stat) {
    final percentage = stat.expected > 0 ? (stat.collected / stat.expected) * 100 : 0.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stat.month,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: percentage >= 100 ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(
              percentage >= 100 ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${stat.collected.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
              Text(
                '${stat.expected.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopResidents() {
    if (_overview!.topResidents.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            'Top Résidents',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          ..._overview!.topResidents.take(5).map((resident) => _buildTopResident(resident)),
        ],
      ),
    );
  }

  Widget _buildTopResident(TopResident resident) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF3B82F6),
            child: Text(
              resident.name.isNotEmpty ? resident.name[0].toUpperCase() : 'R',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  '${resident.paymentCount} paiements',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${resident.totalPaid.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF10B981),
                ),
              ),
              Text(
                resident.lastPaymentDate,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  

  Widget _buildNotification(PaymentNotification notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w600,
                    color: const Color(0xFF1E293B),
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

  void _showNotificationsSheet() async {
    try {
      final items = _notifications.isNotEmpty
          ? _notifications
          : (await _api.getPaymentNotifications())
              .map((n) => PaymentNotification.fromJson(n))
              .toList();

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
                        itemBuilder: (_, i) => _buildNotification(items[i]),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      _showSnackBar('Erreur de chargement des notifications', true);
    }
  }

  Widget _buildNoBudgetCard() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 48,
              color: Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucun budget configuré',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Créez un budget pour commencer à suivre vos finances',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _showCreateBudgetDialog,
            icon: const Icon(Icons.add),
            label: const Text('Créer un budget'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateBudgetDialog() {
    final TextEditingController budgetController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer un budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Budget total (TND)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('Année: $_selectedYear'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final budget = double.tryParse(budgetController.text);
              if (budget != null && budget > 0) {
                try {
                  setState(() => _loading = true);
                  print('=== CREATING BUDGET ===');
                  print('Budget amount: $budget TND');
                  print('Year: $_selectedYear');
                  
                  final result = await _api.createOrUpdateBudget(
                    totalBudget: budget,
                    year: _selectedYear,
                  );
                  
                  print('Budget creation result: $result');
                  Navigator.pop(context);
                  
                  print('Reloading data after budget creation...');
                  await _loadData(); // Wait for data to reload
                  
                  // If still no budget after reload, try to create one from the creation result
                  if (_overview?.currentBudget == null) {
                    print('No budget found after reload, trying to create from result...');
                    try {
                      final budget = Budget.fromJson(result);
                      setState(() {
                        _overview = BudgetOverview(
                          currentBudget: budget,
                          totalCollected: _overview?.totalCollected ?? 0.0,
                          totalExpected: _overview?.totalExpected ?? budget.totalBudget,
                          totalResidents: _overview?.totalResidents ?? 0,
                          paidResidents: _overview?.paidResidents ?? 0,
                          collectionRate: _overview?.collectionRate ?? 0.0,
                          monthlyStats: _overview?.monthlyStats ?? [],
                          topResidents: _overview?.topResidents ?? [],
                        );
                      });
                    } catch (e) {
                      print('Error creating budget from result: $e');
                    }
                  }
                  
                  _showSnackBar('Budget créé avec succès');
                } catch (e) {
                  setState(() => _loading = false);
                  print('Error creating budget: $e');
                  _showSnackBar('Erreur lors de la création du budget: $e', true);
                }
              } else {
                _showSnackBar('Veuillez entrer un montant valide', true);
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }
}
