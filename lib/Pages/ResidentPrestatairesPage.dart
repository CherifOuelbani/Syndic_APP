import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/residant_nav_bar.dart';
import 'package:flutter_application_1/components/api_service.dart';

class ResidentPrestatairesPage extends StatefulWidget {
  const ResidentPrestatairesPage({super.key});

  @override
  State<ResidentPrestatairesPage> createState() => _ResidentPrestatairesPageState();
}

class _ResidentPrestatairesPageState extends State<ResidentPrestatairesPage> {
  final ApiService _api = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _items = [];
  final TextEditingController _search = TextEditingController();
  String? _role;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _role = await ApiService.getSavedRole();
    await _load();
  }

  Future<void> _load({String? query}) async {
    setState(() => _loading = true);
    try {
      final data = await _api.getPrestataires(search: query);
      setState(() => _items = data);
      // Debug: print first few
      // ignore: avoid_print
      if (data.isNotEmpty) print('Loaded ${data.length} prestataires. First: ${data.first}');
    } catch (_) {
      setState(() => _items = []);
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
          'Prestataires',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: const ResidentNavBar(currentIndex: 2),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF4444).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: const [
                Icon(Icons.handshake_outlined, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Partenaires de confiance',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Rechercher un prestataire...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (q) => _load(query: q.trim()),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _load(query: _search.text.trim()),
                    child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final p = _items[index];
                final name = (p['name'] ?? p['nom'] ?? '').toString();
                final metier = (p['metier'] ?? p['job'] ?? p['profession'] ?? '').toString();
                final statut = (p['statut'] ?? p['status'] ?? '').toString();
                final available = statut.toLowerCase().contains('dispon');
                final avatarUrl = (p['avatar_url'] ?? p['photo'] ?? '').toString();
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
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
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF667EEA).withOpacity(0.1),
                      backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl.isEmpty ? const Icon(Icons.person, color: Color(0xFF667EEA)) : null,
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      metier,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                    onTap: (_role == 'syndic')
                        ? () => _openInterventionDialog(context, p)
                        : null,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: available
                            ? const Color(0xFF10B981).withOpacity(0.1)
                            : const Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statut.isEmpty ? (available ? 'Disponible' : 'Occupé') : statut,
                        style: TextStyle(
                          color: available
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
                  ),
          ),
        ],
      ),
    );
  }

  void _openInterventionDialog(BuildContext context, Map<String, dynamic> p) {
    final TextEditingController msg = TextEditingController();
    String priority = 'normal'; // map to backend-accepted value
    String? date;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: Text('Demande d\'intervention à ${(p['name'] ?? p['nom'] ?? '').toString()}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: msg,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: priority,
                  items: const [
                    DropdownMenuItem(value: 'normal', child: Text('Normale')),
                    DropdownMenuItem(value: 'urgent', child: Text('Haute (Urgent)')),
                  ],
                  onChanged: (v) => setState(() => priority = v ?? 'normale'),
                  decoration: const InputDecoration(labelText: 'Priorité'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Date planifiée (optionnelle)',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(now.year - 1),
                      lastDate: DateTime(now.year + 2),
                    );
                    if (picked != null) {
                      date = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                      setState(() {});
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                final message = msg.text.trim();
                if (message.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez saisir un message')));
                  return;
                }
                try {
                  await _api.requestIntervention(
                    prestataireId: p['id'],
                    message: message,
                    priority: priority,
                    scheduledDate: date,
                    residenceCode: await _api.getSavedResidenceCode(),
                  );
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demande envoyée au prestataire')));
                  }
                } catch (e) {
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                  }
                }
              },
              child: const Text('Envoyer'),
            ),
          ],
        );
      }),
    );
  }
}
