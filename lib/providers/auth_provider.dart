import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (isLoggedIn) {
      _currentUser = await DatabaseService.instance.getUser();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String name, String email) async {
    print('🔐 Login attempt: name=$name, email=$email');
    _isLoading = true;
    notifyListeners();

    try {
      print('📝 Step 1: Creating user object...');
      final user = User(
        id: const Uuid().v4(),
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );

      print('👤 Step 2: User created: ${user.id}');
      print('💾 Step 3: Getting database instance...');
      await DatabaseService.instance.saveUser(user);
      print('✅ Step 4: User saved to database');
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      print('✅ Session saved');

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      print('✅ Login successful');
      return true;
    } catch (e) {
      print('❌ Login error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateUserProfile({
    required String name,
    required String email,
    String? profileImagePath,
  }) async {
    if (_currentUser == null) {
      throw Exception('Aucun utilisateur connecté');
    }

    _isLoading = true;
    notifyListeners();

    try {
      final updatedUser = _currentUser!.copyWith(
        name: name,
        email: email,
        profileImagePath: profileImagePath,
      );

      await DatabaseService.instance.saveUser(updatedUser);
      _currentUser = updatedUser;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    _currentUser = null;
    notifyListeners();
  }
}
