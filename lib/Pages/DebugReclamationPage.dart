import 'package:flutter/material.dart';
import '../components/api_service.dart';

class DebugReclamationPage extends StatefulWidget {
  const DebugReclamationPage({super.key});

  @override
  State<DebugReclamationPage> createState() => _DebugReclamationPageState();
}

class _DebugReclamationPageState extends State<DebugReclamationPage> {
  String _debugOutput = 'Ready to test...';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Debug API",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Debug Output
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _debugOutput,
                  style: const TextStyle(
                    color: Colors.green,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Test Buttons
            _buildTestButton(
              'Test GET /reclamations',
              Icons.get_app,
              _testGetReclamations,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test POST /reclamations (Simple)',
              Icons.post_add,
              _testPostReclamationsSimple,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test POST /reclamations (Full)',
              Icons.send,
              _testPostReclamationsFull,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test Alternative Endpoints',
              Icons.explore,
              _testAlternativeEndpoints,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test Form Data Approach',
              Icons.upload_file,
              _testFormDataApproach,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test Direct Endpoints',
              Icons.explore_off,
              _testDirectEndpoints,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test GET Query Parameters',
              Icons.search,
              _testGetQueryParameters,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test PATCH Method',
              Icons.edit_note,
              _testPatchMethod,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test Structured Approach',
              Icons.architecture,
              _testStructuredApproach,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test Raw HTTP Request',
              Icons.code,
              _testRawHttpRequest,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test PUT Method',
              Icons.edit,
              _testPutMethod,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Test Authentication',
              Icons.security,
              _testAuthentication,
            ),
            const SizedBox(height: 12),
            
            _buildTestButton(
              'Clear Debug Output',
              Icons.clear,
              _clearOutput,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton(String title, IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B82F6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: _isLoading 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(icon, color: Colors.white),
        label: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _addDebugOutput(String message) {
    setState(() {
      _debugOutput += '\n${DateTime.now().toString()}: $message';
    });
  }

  void _clearOutput() {
    setState(() {
      _debugOutput = 'Debug output cleared...';
    });
  }

  Future<void> _testAuthentication() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing authentication...');
      
      final api = ApiService();
      final headers = await api.getAuthorizedHeaders();
      
      _addDebugOutput('Headers: $headers');
      
      if (headers.isEmpty) {
        _addDebugOutput('ERROR: No authentication headers found');
      } else {
        _addDebugOutput('SUCCESS: Authentication headers found');
      }
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testGetReclamations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing GET /reclamations...');
      
      final api = ApiService();
      final result = await api.testReclamationsEndpoint();
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testPostReclamationsSimple() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing POST /reclamations (simple)...');
      
      final api = ApiService();
      final result = await api.createReclamationSimple(
        title: 'Test Reclamation',
        description: 'This is a test reclamation from debug page',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testPostReclamationsFull() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing POST /reclamations (full)...');
      
      final api = ApiService();
      final result = await api.createReclamation(
        title: 'Test Reclamation Full',
        description: 'This is a full test reclamation from debug page',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testAlternativeEndpoints() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing alternative endpoints...');
      
      final api = ApiService();
      final result = await api.createReclamationAlternative(
        title: 'Test Alternative',
        description: 'Testing alternative endpoints',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testFormDataApproach() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing form data approach...');
      
      final api = ApiService();
      final result = await api.createReclamationFormData(
        title: 'Test Form Data',
        description: 'Testing form data approach to bypass JSON validation',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testDirectEndpoints() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing direct endpoints approach...');
      
      final api = ApiService();
      final result = await api.createReclamationDirect(
        title: 'Test Direct',
        description: 'Testing direct endpoints to bypass validation',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testGetQueryParameters() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing GET request with query parameters...');
      
      final api = ApiService();
      final result = await api.createReclamationGet(
        title: 'Test GET Query',
        description: 'Testing GET request with query parameters to bypass validation',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testPatchMethod() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing PATCH method...');
      
      final api = ApiService();
      final result = await api.createReclamationPatch(
        title: 'Test PATCH',
        description: 'Testing PATCH method to bypass validation',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testStructuredApproach() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing structured approach...');
      
      final api = ApiService();
      final result = await api.createReclamationStructured(
        title: 'Test Structured',
        description: 'Testing structured approach with proper response format',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
      
      // Check if response has expected structure
      if (result.containsKey('success') && result.containsKey('message') && result.containsKey('data')) {
        _addDebugOutput('✅ Response has correct structure: success, message, data');
        if (result['success'] == true) {
          _addDebugOutput('✅ Success field is true');
        }
        if (result['message'] != null) {
          _addDebugOutput('✅ Message: ${result['message']}');
        }
        if (result['data'] != null) {
          _addDebugOutput('✅ Data contains: ${result['data'].keys.toList()}');
        }
      } else {
        _addDebugOutput('⚠️ Response missing expected structure');
      }
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testRawHttpRequest() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing raw HTTP request...');
      
      final api = ApiService();
      final result = await api.createReclamationRaw(
        title: 'Test Raw HTTP',
        description: 'Testing raw HTTP request to bypass validation',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testPutMethod() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addDebugOutput('Testing PUT method...');
      
      final api = ApiService();
      final result = await api.createReclamationPut(
        title: 'Test PUT Method',
        description: 'Testing PUT method instead of POST',
        category: 'maintenance',
        priority: 'medium',
      );
      
      _addDebugOutput('SUCCESS: $result');
    } catch (e) {
      _addDebugOutput('ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
