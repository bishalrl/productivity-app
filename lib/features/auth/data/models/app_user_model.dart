import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:mydays/features/auth/domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.email,
    super.displayName,
  });

  factory AppUserModel.fromFirebase(fb.User user) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  Map<String, dynamic> toFirestoreProfile({required String timezone}) {
    return {
      'email': email,
      'displayName': displayName,
      'timezone': timezone,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
