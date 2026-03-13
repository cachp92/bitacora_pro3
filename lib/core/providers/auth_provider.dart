import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/repository/auth_repository.dart';
import '../../shared/models/app_user.dart';

/// Estado de autenticación de Firebase (User crudo)
final firebaseAuthProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// AppUser resuelto con rol desde Firestore
final appUserProvider = FutureProvider<AppUser?>((ref) async {
  final authState = ref.watch(firebaseAuthProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      return ref.read(authRepositoryProvider).getAppUser(user.uid);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
