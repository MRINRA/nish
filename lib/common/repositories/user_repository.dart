import 'package:drift/drift.dart';
import '../../database/app_database.dart';

class UserRepository {
  final AppDatabase _db;

  UserRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  Stream<UserProfile?> watchUserProfile() {
    return (_db.select(_db.userProfiles)..limit(1)).watchSingleOrNull();
  }

  Future<UserProfile> getUserProfile() async {
    final existing = await (_db.select(_db.userProfiles)..limit(1)).getSingleOrNull();
    if (existing != null) return existing;

    // Create default profile if none exists
    final id = await _db.into(_db.userProfiles).insert(
          UserProfilesCompanion(
            preferredLanguage: const Value('en'),
            waterGoalMl: const Value(2000.0),
            proteinGoalG: const Value(150.0),
            savingsGoal: const Value(10000.0),
            isSetupComplete: const Value(false),
            heightCm: const Value(170.0),
            startingWeightKg: const Value(70.0),
            currentWeightKg: const Value(70.0),
          ),
        );
    return (await (_db.select(_db.userProfiles)..where((t) => t.id.equals(id))).getSingle());
  }

  Future<void> updateProfile(UserProfilesCompanion companion) async {
    final profile = await getUserProfile();
    await (_db.update(_db.userProfiles)..where((t) => t.id.equals(profile.id))).write(companion);
  }

  Future<void> markSetupComplete() async {
    final profile = await getUserProfile();
    await (_db.update(_db.userProfiles)..where((t) => t.id.equals(profile.id)))
        .write(const UserProfilesCompanion(isSetupComplete: Value(true)));
  }
}
