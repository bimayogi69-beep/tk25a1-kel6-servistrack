import 'package:flutter/foundation.dart';

import '../services/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  bool get signedIn =>
      isSupabaseConfigured && db.auth.currentUser != null;

  Future<void> login(String email, String password) async {
    await db.auth.signInWithPassword(email: email, password: password);
    notifyListeners();
  }

  Future<void> logout() async {
    await db.auth.signOut();
    notifyListeners();
  }
}
