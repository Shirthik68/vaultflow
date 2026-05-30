import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/ocr_scan_model.dart';
import 'package:vaultflow/shared/models/insight_model.dart';
import 'package:vaultflow/core/database/isar_database.dart';

class OcrHistoryRepository {
  final Isar _isar;

  OcrHistoryRepository(this._isar);

  Future<List<OcrScanModel>> getAll() async {
    return _isar.ocrScanModels.where().sortByScannedAtDesc().findAll();
  }

  Future<OcrScanModel?> getByUid(String uid) async {
    return _isar.ocrScanModels.filter().uidEqualTo(uid).findFirst();
  }

  Future<int> add(OcrScanModel scan) async {
    late int id;
    await _isar.writeTxn(() async {
      id = await _isar.ocrScanModels.put(scan);
    });
    return id;
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.ocrScanModels.delete(id);
    });
  }

  Future<int> count() async {
    return _isar.ocrScanModels.count();
  }
}

class InsightRepository {
  final Isar _isar;

  InsightRepository(this._isar);

  Future<List<InsightModel>> getAll() async {
    return _isar.insightModels.where().sortByGeneratedAtDesc().findAll();
  }

  Future<List<InsightModel>> getActive() async {
    return _isar.insightModels
        .filter()
        .isDismissedEqualTo(false)
        .sortByGeneratedAtDesc()
        .findAll();
  }

  Future<List<InsightModel>> getBySeverity(String severity) async {
    return _isar.insightModels
        .filter()
        .severityEqualTo(severity)
        .isDismissedEqualTo(false)
        .findAll();
  }

  Future<int> add(InsightModel insight) async {
    late int id;
    await _isar.writeTxn(() async {
      id = await _isar.insightModels.put(insight);
    });
    return id;
  }

  Future<void> addAll(List<InsightModel> insights) async {
    await _isar.writeTxn(() async {
      await _isar.insightModels.putAll(insights);
    });
  }

  Future<void> dismiss(String uid) async {
    final insight = await _isar.insightModels.filter().uidEqualTo(uid).findFirst();
    if (insight != null) {
      insight.isDismissed = true;
      insight.dismissedAt = DateTime.now();
      await _isar.writeTxn(() async {
        await _isar.insightModels.put(insight);
      });
    }
  }

  Future<void> markActioned(String uid) async {
    final insight = await _isar.insightModels.filter().uidEqualTo(uid).findFirst();
    if (insight != null) {
      insight.isActioned = true;
      await _isar.writeTxn(() async {
        await _isar.insightModels.put(insight);
      });
    }
  }

  Future<void> clearOld({int daysOld = 30}) async {
    final cutoff = DateTime.now().subtract(Duration(days: daysOld));
    await _isar.writeTxn(() async {
      await _isar.insightModels
          .filter()
          .generatedAtLessThan(cutoff)
          .isDismissedEqualTo(true)
          .deleteAll();
    });
  }

  Future<void> replaceAll(List<InsightModel> insights) async {
    await _isar.writeTxn(() async {
      await _isar.insightModels.clear();
      await _isar.insightModels.putAll(insights);
    });
  }

  Stream<void> watchAll() {
    return _isar.insightModels.watchLazy();
  }
}

final ocrHistoryRepositoryProvider = Provider<OcrHistoryRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return OcrHistoryRepository(isar);
});

final insightRepositoryProvider = Provider<InsightRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return InsightRepository(isar);
});
