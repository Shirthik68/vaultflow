import 'package:isar/isar.dart';

part 'user_profile_model.g.dart';

@collection
class UserProfileModel {
  Id id = 0; // Singleton — only one profile record

  @Index(unique: true)
  late String uid;

  late String displayName;
  late String email;
  String? avatarUrl;
  late String premiumTier; // 'Free', 'Premium', 'Quantum VIP'
  late double monthlyBudgetLimit;
  late DateTime createdAt;
  late DateTime updatedAt;

  UserProfileModel();

  factory UserProfileModel.create({
    required String uid,
    required String displayName,
    required String email,
    String? avatarUrl,
    String premiumTier = 'Free',
    double monthlyBudgetLimit = 50000.0,
  }) {
    final now = DateTime.now();
    return UserProfileModel()
      ..uid = uid
      ..displayName = displayName
      ..email = email
      ..avatarUrl = avatarUrl
      ..premiumTier = premiumTier
      ..monthlyBudgetLimit = monthlyBudgetLimit
      ..createdAt = now
      ..updatedAt = now;
  }
}
