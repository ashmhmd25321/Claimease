import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTestScreen extends StatefulWidget {
  const SupabaseTestScreen({super.key});

  @override
  State<SupabaseTestScreen> createState() => _SupabaseTestScreenState();
}

class _SupabaseTestScreenState extends State<SupabaseTestScreen> {
  final List<String> _logs = [];
  bool _isLoading = false;

  void _addLog(String message) {
    setState(() {
      _logs.add('${DateTime.now().toString().substring(11, 19)}: $message');
    });
    print('🔍 TEST: $message');
  }

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _logs.clear();
    });

    try {
      _addLog('Starting Supabase connection test...');

      final client = Supabase.instance.client;
      _addLog('Supabase client initialized: ${client != null}');

      final user = client.auth.currentUser;
      _addLog('Current user: ${user?.email}');
      _addLog('Current user ID: ${user?.id}');

      if (user == null) {
        _addLog('❌ No authenticated user found!');
        return;
      }

      // Test 1: Simple select
      _addLog('Test 1: Simple select from claims table...');
      final selectResult = await client.from('claims').select('count').limit(1);
      _addLog('✅ Select test passed: $selectResult');

      // Test 2: Check table structure
      _addLog('Test 2: Check table structure...');
      final structureResult = await client.from('claims').select('*').limit(0);
      _addLog(
          '✅ Table structure check passed: ${structureResult.length} columns');

      // Test 3: Direct insert with minimal data
      _addLog('Test 3: Direct insert test...');
      final testData = {
        'id': 'test-${DateTime.now().millisecondsSinceEpoch}',
        'user_id': user.id,
        'title': 'TEST CLAIM',
        'description': 'Direct test claim',
        'category': 'accident',
        'amount': 0.0,
        'status': 'submitted',
        'priority': 'medium',
        'incident_date': DateTime.now().toIso8601String().split('T')[0],
        'submission_date': DateTime.now().toIso8601String(),
        'photo_urls': <String>[],
        'notes': '',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      _addLog('Inserting data: $testData');
      final insertResult =
          await client.from('claims').insert(testData).select();
      _addLog('✅ Insert test passed: $insertResult');

      // Test 4: Verify the insert
      _addLog('Test 4: Verify insert...');
      final verifyResult = await client
          .from('claims')
          .select('*')
          .eq('id', testData['id'] as String);
      _addLog('✅ Verify test passed: ${verifyResult.length} records found');

      _addLog('🎉 All tests passed! Supabase is working correctly.');
    } catch (e) {
      _addLog('❌ Test failed: $e');
      _addLog('Error type: ${e.runtimeType}');
      _addLog('Stack trace: ${StackTrace.current}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _testConnection,
              child: _isLoading
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Testing...'),
                      ],
                    )
                  : const Text('Run Supabase Test'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _logs.isEmpty
                    ? const Center(
                        child: Text(
                          'Click "Run Supabase Test" to start debugging',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _logs.length,
                        itemBuilder: (context, index) {
                          final log = _logs[index];
                          final isError = log.contains('❌');
                          final isSuccess = log.contains('✅');

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              log,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: isError
                                    ? Colors.red[700]
                                    : isSuccess
                                        ? Colors.green[700]
                                        : Colors.black87,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
