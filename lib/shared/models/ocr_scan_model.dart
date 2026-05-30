import 'package:isar/isar.dart';

part 'ocr_scan_model.g.dart';

@collection
class OcrScanModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;

  late String merchantName;
  late double totalAmount;
  late double taxAmount;
  String? gstNumber;
  String? rawText;

  late List<String> itemNames;
  late List<double> itemAmounts;

  late String category;
  String? associatedTransactionUid;

  DateTime? receiptDate;
  late DateTime scannedAt;

  OcrScanModel();

  factory OcrScanModel.create({
    required String uid,
    required String merchantName,
    required double totalAmount,
    double taxAmount = 0.0,
    String? gstNumber,
    String? rawText,
    List<String> itemNames = const [],
    List<double> itemAmounts = const [],
    String category = 'Shopping',
    String? associatedTransactionUid,
    DateTime? receiptDate,
  }) {
    return OcrScanModel()
      ..uid = uid
      ..merchantName = merchantName
      ..totalAmount = totalAmount
      ..taxAmount = taxAmount
      ..gstNumber = gstNumber
      ..rawText = rawText
      ..itemNames = itemNames
      ..itemAmounts = itemAmounts
      ..category = category
      ..associatedTransactionUid = associatedTransactionUid
      ..receiptDate = receiptDate
      ..scannedAt = DateTime.now();
  }
}
