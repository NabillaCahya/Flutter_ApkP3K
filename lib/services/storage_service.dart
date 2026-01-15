import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _currentRoleKey = 'current_role';
  static const String _isInitializedKey = 'is_initialized';

  /// Initialize demo accounts on first run
  static Future<void> initializeDemoAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if already initialized
      if (prefs.getBool(_isInitializedKey) == true) {
        print('✅ Demo accounts already initialized');
        return;
      }

      // Clear existing data
      await prefs.remove(_usersKey);

      // Create demo accounts
      final users = {
        'user@gmail.com': {
          'email': 'user@gmail.com',
          'password': '123456',
          'name': 'User Demo',
          'position': 'User',
          'registeredAt': DateTime.now().toIso8601String(),
        },
        'pengawas@gmail.com': {
          'email': 'pengawas@gmail.com',
          'password': '123456',
          'name': 'Pengawas Demo',
          'position': 'Pengawas',
          'registeredAt': DateTime.now().toIso8601String(),
        },
        'admin@gmail.com': {
          'email': 'admin@gmail.com',
          'password': '123456',
          'name': 'Admin Demo',
          'position': 'Admin',
          'registeredAt': DateTime.now().toIso8601String(),
        },
      };

      await prefs.setString(_usersKey, jsonEncode(users));
      await prefs.setBool(_isInitializedKey, true);

      print('✅ Demo accounts initialized successfully');
      print('📧 Available accounts:');
      print('   User: user@gmail.com / 123456');
      print('   Pengawas: pengawas@gmail.com / 123456');
      print('   Admin: admin@gmail.com / 123456');
    } catch (e) {
      print('❌ Error initializing demo accounts: $e');
    }
  }

  /// Simpan user baru saat register
  static Future<bool> registerUser({
    required String email,
    required String password,
    required String name,
    required String position,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;

      // Cek apakah email sudah terdaftar
      if (users.containsKey(email)) {
        return false; // Email sudah terdaftar
      }

      // Simpan user baru
      users[email] = {
        'email': email,
        'password': password,
        'name': name,
        'position': position,
        'registeredAt': DateTime.now().toIso8601String(),
      };

      await prefs.setString(_usersKey, jsonEncode(users));
      return true;
    } catch (e) {
      print('Error registering user: $e');
      return false;
    }
  }

  /// Login user dan simpan session
  static Future<bool> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;

      // Cek apakah user ada dan password benar
      if (!users.containsKey(email)) {
        return false; // User tidak ditemukan
      }

      final user = users[email] as Map<String, dynamic>;
      if (user['password'] != password) {
        return false; // Password salah
      }

      // Simpan current user dan role
      await prefs.setString(_currentUserKey, jsonEncode(user));
      await prefs.setString(_currentRoleKey, user['position']);

      return true;
    } catch (e) {
      print('Error logging in: $e');
      return false;
    }
  }

  /// Dapatkan current user yang login
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);

      if (userJson == null) {
        return null;
      }

      return jsonDecode(userJson) as Map<String, dynamic>;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  /// Dapatkan role user yang login
  static Future<String?> getCurrentRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_currentRoleKey);
    } catch (e) {
      print('Error getting current role: $e');
      return null;
    }
  }

  /// Cek apakah user sudah login
  static Future<bool> isUserLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_currentUserKey);
    } catch (e) {
      print('Error checking login status: $e');
      return false;
    }
  }

  /// Logout user
  static Future<bool> logoutUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
      await prefs.remove(_currentRoleKey);
      return true;
    } catch (e) {
      print('Error logging out: $e');
      return false;
    }
  }

  /// Dapatkan semua users (untuk development/testing)
  static Future<Map<String, dynamic>> getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      return jsonDecode(usersJson) as Map<String, dynamic>;
    } catch (e) {
      print('Error getting all users: $e');
      return {};
    }
  }

  /// Clear semua data (untuk testing)
  static Future<bool> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_usersKey);
      await prefs.remove(_currentUserKey);
      await prefs.remove(_currentRoleKey);
      return true;
    } catch (e) {
      print('Error clearing data: $e');
      return false;
    }
  }
}
