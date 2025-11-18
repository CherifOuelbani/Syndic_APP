import 'package:flutter/material.dart';

class SimpleReclamationsPage extends StatefulWidget {
  const SimpleReclamationsPage({super.key});

  @override
  State<SimpleReclamationsPage> createState() => _SimpleReclamationsPageState();
}

class _SimpleReclamationsPageState extends State<SimpleReclamationsPage> {
  List<Map<String, dynamic>> _reclamations = [];

  @override
  void initState() {
    super.initState();
    _addTestData();
  }

  void _addTestData() {
    setState(() {
      _reclamations = [
        {
          'id': 1,
          'title': 'Test Reclamation 1',
          'description': 'This is a test reclamation. Tap me!',
          'status': 'pending',
          'user': {'name': 'Test User'},
          'created_at': DateTime.now().toIso8601String(),
        },
        {
          'id': 2,
          'title': 'Test Reclamation 2',
          'description': 'Another test reclamation. Try clicking me!',
          'status': 'in_progress',
          'user': {'name': 'Test User 2'},
          'created_at': DateTime.now().toIso8601String(),
        },
        {
          'id': 3,
          'title': 'Test Reclamation 3',
          'description': 'This one is resolved. Still clickable!',
          'status': 'resolved',
          'user': {'name': 'Test User 3'},
          'created_at': DateTime.now().toIso8601String(),
        },
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Reclamations Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Test buttons
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    print('=== BASIC BUTTON TEST ===');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Basic button works!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('Test Basic Button'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    print('=== NAVIGATION TEST ===');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(title: const Text('Test Page')),
                          body: const Center(
                            child: Text('Navigation works!'),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Test Navigation'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    print('=== ADDING MORE DATA ===');
                    setState(() {
                      _reclamations.add({
                        'id': _reclamations.length + 1,
                        'title': 'New Test Reclamation ${_reclamations.length + 1}',
                        'description': 'This is a new test reclamation added dynamically.',
                        'status': 'pending',
                        'user': {'name': 'Dynamic User'},
                        'created_at': DateTime.now().toIso8601String(),
                      });
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('New reclamation added!'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  },
                  child: const Text('Add More Data'),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.yellow[100],
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      print('=== YELLOW CONTAINER TAPPED ===');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Yellow container tapped!'),
                          backgroundColor: Colors.yellow,
                        ),
                      );
                    },
                    child: const Text(
                      'TAP THIS YELLOW CONTAINER TO TEST TOUCH EVENTS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          // Reclamations list
          Expanded(
            child: ListView.builder(
              itemCount: _reclamations.length,
              itemBuilder: (context, index) {
                final reclamation = _reclamations[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: GestureDetector(
                    onTap: () {
                      print('=== GESTURE DETECTOR TAPPED! Index: $index ===');
                      print('Title: ${reclamation['title']}');
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('GestureDetector tapped: ${reclamation['title']}'),
                          backgroundColor: Colors.purple,
                        ),
                      );
                    },
                    child: ListTile(
                      title: Text(
                        reclamation['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(reclamation['description']),
                      trailing: const Icon(Icons.arrow_forward),
                      onTap: () {
                      print('=== RECLAMATION TAPPED! Index: $index ===');
                      print('Title: ${reclamation['title']}');
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Tapped: ${reclamation['title']}'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      
                      // Test navigation to a simple page first
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Scaffold(
                            appBar: AppBar(
                              title: Text('Details: ${reclamation['title']}'),
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            body: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Title: ${reclamation['title']}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Description: ${reclamation['description']}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Status: ${reclamation['status']}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Go Back'),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Edit button works!'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    },
                                    child: const Text('Edit (Test)'),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Delete Confirmation'),
                                          content: const Text('Are you sure you want to delete this reclamation?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text('Delete button works!'),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              },
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Delete (Test)'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
