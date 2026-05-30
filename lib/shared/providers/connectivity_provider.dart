import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityNotifier extends AutoDisposeAsyncNotifier<bool> with WidgetsBindingObserver {
  @override
  Future<bool> build() async {
    // Register lifecycle observer to re-check connection when app resumes
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
    });

    return _checkConnection();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      _triggerCheck();
    }
  }

  Future<void> _triggerCheck() async {
    final online = await _checkConnection();
    if (state.valueOrNull != online) {
      state = AsyncValue.data(online);
    }
  }

  Future<bool> _checkConnection() async {
    try {
      // Direct lookup with short timeout. Safe, zero-polling.
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false; // Offline or lookup failed
    }
  }
}

final connectivityProvider = AutoDisposeAsyncNotifierProvider<ConnectivityNotifier, bool>(
  ConnectivityNotifier.new,
);
