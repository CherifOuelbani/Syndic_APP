import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/api_service.dart';
import 'package:image_picker/image_picker.dart';

class AjouterAnnoncePage extends StatelessWidget {
  final dynamic annonceId; // if provided, page will update instead of create
  final String? initialTitre;
  final String? initialDate;
  final String? initialDescription;
  final String? initialPriority; // 'haute' | 'normale'

  const AjouterAnnoncePage({super.key, this.annonceId, this.initialTitre, this.initialDate, this.initialDescription, this.initialPriority});

  @override
  Widget build(BuildContext context) {
    final TextEditingController titreController = TextEditingController(text: initialTitre ?? '');
    final TextEditingController dateController = TextEditingController(text: initialDate ?? '');
    final TextEditingController descriptionController = TextEditingController(text: initialDescription ?? '');
    final ValueNotifier<bool> submitting = ValueNotifier<bool>(false);
    final ValueNotifier<String> priority = ValueNotifier<String>(
      (initialPriority == 'haute' || initialPriority == 'normale') ? initialPriority! : 'normale',
    );
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final ValueNotifier<XFile?> pickedImage = ValueNotifier<XFile?>(null);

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
                spreadRadius: 0,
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
        title: Text(
          annonceId == null ? "Ajouter une annonce" : "Modifier l'annonce",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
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
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.campaign_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Nouvelle Annonce",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Partagez une information importante",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Form Fields
              Form(
                key: formKey,
                child: Column(
                  children: [
                    _buildModernTextField(
                      "Titre",
                      titreController,
                      Icons.title_outlined,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Le titre doit contenir au moins 3 caractères'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    _buildModernTextField(
                      "Date",
                      dateController,
                      Icons.calendar_today_outlined,
                      readOnly: true,
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: now,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 2),
                        );
                        if (picked != null) {
                          // ISO string yyyy-MM-dd for backend compatibility
                          final iso = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          dateController.text = iso;
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildModernTextField(
                      "Description",
                      descriptionController,
                      Icons.description_outlined,
                      maxLines: 4,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'La description doit contenir au moins 10 caractères'
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Priority selector
              ValueListenableBuilder<String>(
                valueListenable: priority,
                builder: (context, value, _) {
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: DropdownButtonFormField<String>(
                      value: value,
                      decoration: const InputDecoration(
                        labelText: 'Priorité',
                        border: InputBorder.none,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'normale', child: Text('Normale')),
                        DropdownMenuItem(value: 'haute', child: Text('Haute (Urgent)')),
                      ],
                      onChanged: (v) {
                        if (v != null) priority.value = v;
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Photo Upload Section
              GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                  pickedImage.value = img;
                },
                child: Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF667EEA).withOpacity(0.3),
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        spreadRadius: 0,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ValueListenableBuilder<XFile?>(
                    valueListenable: pickedImage,
                    builder: (context, file, _) {
                      if (file == null) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF667EEA).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.add_photo_alternate_outlined,
                                color: Color(0xFF667EEA),
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Ajouter une photo",
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              // ignore: deprecated_member_use
                              File(file.path),
                              height: 64,
                              width: 64,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              file.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFF64748B)),
                            ),
                          ),
                          IconButton(
                            onPressed: () => pickedImage.value = null,
                            icon: const Icon(Icons.close, color: Color(0xFFEF4444)),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              ValueListenableBuilder<bool>(
                valueListenable: submitting,
                builder: (context, isSubmitting, _) {
                  return Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF667EEA).withOpacity(0.3),
                          spreadRadius: 0,
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final titre = titreController.text.trim();
                              final description = descriptionController.text.trim();
                              final date = dateController.text.trim();
                              submitting.value = true;
                              final api = ApiService();
                              try {
                                if (annonceId == null) {
                                  await api.createAnnonce(
                                    title: titre,
                                    description: description,
                                    priority: priority.value,
                                    date: date.isEmpty ? null : date,
                                    imagePath: pickedImage.value?.path,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Annonce publiée')),
                                    );
                                  }
                                } else {
                                  await api.updateAnnonce(
                                    annonceId,
                                    title: titre,
                                    description: description,
                                    priority: priority.value,
                                    date: date.isEmpty ? null : date,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Annonce mise à jour')),
                                    );
                                  }
                                }
                                if (context.mounted) Navigator.pop(context, true);
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Erreur: $e')),
                                  );
                                }
                              } finally {
                                submitting.value = false;
                              }
                            },
                      child: Text(
                        annonceId == null ? "Publier l'Annonce" : "Mettre à jour",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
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
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        readOnly: readOnly,
        onTap: onTap,
        validator: validator,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1E293B),
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF667EEA), size: 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF667EEA), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
