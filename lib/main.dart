import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/routing/app_router.dart';
import 'package:vaultflow/core/database/isar_database.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';
import 'package:vaultflow/core/widgets/error_widget.dart';
import 'package:vaultflow/core/services/autonomous_tracker_service.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Global error handlers for production crash prevention
  FlutterError.onError = (FlutterErrorDetails details) {
    debugPrint('FlutterError: ${details.exceptionAsString()}');
    debugPrint('Stack: ${details.stack}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('PlatformDispatcher error: $error');
    debugPrint('Stack: $stack');
    return true; // Prevent crash — error is handled
  };

  // Set system UI navigation colors to fit obsidian dark theme
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: AppTheme.background,
    systemNavigationBarIconBrightness: Brightness.light,
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Lock orientation to vertical for optimized one-handed thumb interaction
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize production Isar database
  bool dbInitialized = false;
  String dbError = '';
  try {
    await IsarDatabase.instance.initialize();
    dbInitialized = IsarDatabase.instance.isInitialized;
  } catch (e) {
    debugPrint("Isar initialization failed: $e");
    dbError = e.toString();
  }

  runApp(
    ProviderScope(
      child: VaultFlowApp(
        dbInitialized: dbInitialized,
        dbError: dbError,
      ),
    ),
  );
}

class VaultFlowApp extends StatefulWidget {
  final bool dbInitialized;
  final String dbError;

  const VaultFlowApp({
    super.key,
    required this.dbInitialized,
    required this.dbError,
  });

  @override
  State<VaultFlowApp> createState() => _VaultFlowAppState();
}

class _VaultFlowAppState extends State<VaultFlowApp> {
  late bool _dbError;
  late String _errorMessage;

  @override
  void initState() {
    super.initState();
    _dbError = !widget.dbInitialized;
    _errorMessage = widget.dbError;
  }

  Future<void> _retryInitialize() async {
    setState(() {
      _dbError = false;
      _errorMessage = '';
    });
    try {
      await IsarDatabase.instance.initialize();
      if (!IsarDatabase.instance.isInitialized) {
        throw Exception("Database failed to report active initialized state.");
      }
      setState(() {
        _dbError = false;
      });
    } catch (e) {
      setState(() {
        _dbError = true;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_dbError) {
      return MaterialApp(
        title: 'VaultFlow Anomaly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          backgroundColor: AppTheme.background,
          body: AppErrorWidget(
            title: 'Quantum Ledger Crash',
            message: 'VaultFlow failed to initialize the secure local database shell.',
            technicalDetails: _errorMessage.isNotEmpty ? _errorMessage : 'IsarInitializationException: late initialization variable "isar" has not been initialized.',
            actionLabel: 'Hard Reset & Rebuild Ledger',
            onRetry: _retryInitialize,
          ),
        ),
      );
    }

    return const _VaultFlowMainApp();
  }
}

class _VaultFlowMainApp extends ConsumerWidget {
  const _VaultFlowMainApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize secure autonomous transaction scanners and interceptors
    ref.watch(autonomousTrackerServiceProvider);

    // Observe theme status if toggle triggers state rebuilds
    final state = ref.watch(financeProvider);

    return MaterialApp.router(
      title: 'VaultFlow',
      debugShowCheckedModeBanner: false,
      themeMode: state.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(), // Fallback if user activates light theme
      darkTheme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
