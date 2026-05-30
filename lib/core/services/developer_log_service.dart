import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

class DevLogEntry {
  final DateTime timestamp;
  final String area; // 'DATABASE', 'SMS_PARSER', 'NOTIFICATIONS', 'OCR', 'ANALYTICS', 'SYSTEM'
  final String message;

  DevLogEntry({
    required this.timestamp,
    required this.area,
    required this.message,
  });

  String get formattedTime {
    return "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}";
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'area': area,
      'message': message,
    };
  }

  static DevLogEntry fromJson(Map<String, dynamic> json) {
    return DevLogEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      area: json['area'] as String,
      message: json['message'] as String,
    );
  }

  @override
  String toString() {
    return "[${timestamp.toIso8601String()}] [$area] $message";
  }
}

class DeveloperLogNotifier extends StateNotifier<List<DevLogEntry>> {
  DeveloperLogNotifier() : super([]) {
    log('SYSTEM', 'Developer diagnostic engine started.');
    _loadPersistedLogs();
  }

  File? _logFile;

  Future<void> _initLogFile() async {
    if (_logFile != null) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      _logFile = File('${dir.path}/diagnostics.log');
    } catch (e) {
      debugPrint('Failed to initialize developer log file: $e');
    }
  }

  Future<void> _loadPersistedLogs() async {
    try {
      await _initLogFile();
      if (_logFile != null && await _logFile!.exists()) {
        final lines = await _logFile!.readAsLines();
        final loaded = <DevLogEntry>[];
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          
          // Simple parsing: [timestamp] [AREA] message
          final match = RegExp(r'^\[([^\]]+)\]\s+\[([^\]]+)\]\s+(.*)$').firstMatch(line);
          if (match != null) {
            final tsStr = match.group(1)!;
            final area = match.group(2)!;
            final msg = match.group(3)!;
            loaded.add(
              DevLogEntry(
                timestamp: DateTime.tryParse(tsStr) ?? DateTime.now(),
                area: area,
                message: msg,
              ),
            );
          }
        }
        
        // Reverse so newest is at the top
        if (loaded.isNotEmpty) {
          state = [...loaded.reversed, ...state].take(250).toList();
        }
      }
    } catch (e) {
      debugPrint('Failed to load persisted logs: $e');
    }
  }

  Future<void> log(String area, String message) async {
    final entry = DevLogEntry(
      timestamp: DateTime.now(),
      area: area.toUpperCase(),
      message: message,
    );
    
    // Keep max 250 log entries in memory
    state = [entry, ...state].take(250).toList();

    // Persist to file asynchronously
    _persistLogEntry(entry);
  }

  Future<void> _persistLogEntry(DevLogEntry entry) async {
    try {
      await _initLogFile();
      if (_logFile != null) {
        // Append entry
        await _logFile!.writeAsString(
          '${entry.toString()}\n',
          mode: FileMode.append,
          flush: true,
        );
        
        // Prune file if too large (> 1000 lines) to prevent disk bloating
        final lines = await _logFile!.readAsLines();
        if (lines.length > 500) {
          final keep = lines.sublist(lines.length - 200);
          await _logFile!.writeAsString('${keep.join('\n')}\n', mode: FileMode.write, flush: true);
        }
      }
    } catch (e) {
      debugPrint('Failed to persist log entry: $e');
    }
  }

  Future<void> clearLogs() async {
    state = [];
    try {
      await _initLogFile();
      if (_logFile != null && await _logFile!.exists()) {
        await _logFile!.delete();
      }
    } catch (e) {
      debugPrint('Failed to delete log file: $e');
    }
    log('SYSTEM', 'Diagnostic log buffer cleared.');
  }

  /// Exports all logs as a structured string formatted for diagnostics
  String exportLogsString() {
    return state.map((e) => e.toString()).join('\n');
  }

  /// Copies all current logs to the system clipboard
  Future<void> copyLogsToClipboard() async {
    final txt = exportLogsString();
    if (txt.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: txt));
    }
  }
}

final developerLogProvider =
    StateNotifierProvider<DeveloperLogNotifier, List<DevLogEntry>>((ref) {
  return DeveloperLogNotifier();
});
