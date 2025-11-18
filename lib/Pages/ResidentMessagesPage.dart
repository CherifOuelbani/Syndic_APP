import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/residant_nav_bar.dart';

class ResidentMessagesPage extends StatelessWidget {
  const ResidentMessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: const ResidentNavBar(currentIndex: 3),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _conversationTile(
            'Syndic',
            'Bonjour, votre demande est en cours...',
            true,
          ),
          _conversationTile('Plombier Henry', 'J\'arrive à 10h demain.', false),
        ],
      ),
    );
  }

  Widget _conversationTile(String name, String lastMessage, bool unread) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        leading: CircleAvatar(child: Text(name[0])),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: unread
            ? Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}
