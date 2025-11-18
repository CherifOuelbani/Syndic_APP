import 'package:flutter/material.dart';
import '../components/prestataire_nav_bar.dart';
import '../components/api_service.dart';

class PrestataireMissionsPage extends StatefulWidget {
  const PrestataireMissionsPage({super.key});

  @override
  State<PrestataireMissionsPage> createState() => _PrestataireMissionsPageState();
}

class _PrestataireMissionsPageState extends State<PrestataireMissionsPage> {
  final ApiService _api = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _missions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _api.getPrestataireMissions();
      setState(() => _missions = data);
    } catch (_) {
      setState(() => _missions = []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Missions',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: const PrestataireNavBar(currentIndex: 0),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _missions.length,
                itemBuilder: (context, index) {
                  final m = _missions[index];
                  final titre = (m['titre'] ?? m['title'] ?? m['subject'] ?? 'Intervention').toString();
                  final residence = (m['residence'] ?? m['residence_name'] ?? '').toString();
                  final date = (m['date'] ?? m['scheduled_date'] ?? m['created_at'] ?? '').toString();
                  final syndicName = (m['syndic_name'] ?? m['requested_by'] ?? m['created_by_name'] ?? '').toString();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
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
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.build_outlined,
                          color: Color(0xFF10B981),
                        ),
                      ),
                      title: Text(
                        titre,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        [
                          if (residence.isNotEmpty) residence,
                          if (date.isNotEmpty) date,
                          if (syndicName.isNotEmpty) 'Syndic: $syndicName',
                        ].join(' · '),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
