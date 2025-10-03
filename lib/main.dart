import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'services/hive_service.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  try {
    print('Initializing Supabase with URL: ${SupabaseConstants.url}');
    print(
        'Initializing Supabase with anonKey: ${SupabaseConstants.anonKey.substring(0, 20)}...');

    await Supabase.initialize(
      url: SupabaseConstants.url,
      anonKey: SupabaseConstants.anonKey,
    );
    print('Supabase initialized successfully');

    // Check for existing session
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      print('Existing session found for user: ${session.user.email}');
    } else {
      print('No existing session found');
    }
  } catch (e) {
    print('Supabase initialization failed: $e');
    print('Error type: ${e.runtimeType}');
    // Continue without Supabase
  }

  // Initialize Hive
  await Hive.initFlutter();
  await HiveService.initialize();

  runApp(const ProviderScope(child: ClaimEaseApp()));
}

class ClaimEaseApp extends ConsumerWidget {
  const ClaimEaseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'ClaimEase+',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
