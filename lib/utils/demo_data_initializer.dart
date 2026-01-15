import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DemoDataInitializer {
  /// Setup demo accounts on first app launch
  static Future<void> initializeDemoAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users') ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;

      // Jika sudah ada users, skip
      if (users.isNotEmpty) {
        print('✅ Users already exist, skipping demo initialization');
        return;
      }

      // Add demo accounts
      users['user@demo.com'] = {
        'email': 'user@demo.com',
        'password': '123456',
        'name': 'User Demo',
        'position': 'User',
        'registeredAt': DateTime.now().toIso8601String(),
      };

      users['pengawas@demo.com'] = {
        'email': 'pengawas@demo.com',
        'password': '123456',
        'name': 'Pengawas Demo',
        'position': 'Pengawas',
        'registeredAt': DateTime.now().toIso8601String(),
      };

      users['admin@demo.com'] = {
        'email': 'admin@demo.com',
        'password': '123456',
        'name': 'Admin Demo',
        'position': 'Admin',
        'registeredAt': DateTime.now().toIso8601String(),
      };

      await prefs.setString('users', jsonEncode(users));

      print('');
      print('✅ Demo accounts created successfully!');
      print('─' * 60);
      print('📋 Available Test Accounts:');
      print('');
      print('👤 User Account:');
      print('   Email    : user@demo.com');
      print('   Password : 123456');
      print('   Role     : User');
      print('');
      print('👁️  Pengawas Account:');
      print('   Email    : pengawas@demo.com');
      print('   Password : 123456');
      print('   Role     : Pengawas');
      print('');
      print('👨‍💼 Admin Account:');
      print('   Email    : admin@demo.com');
      print('   Password : 123456');
      print('   Role     : Admin');
      print('─' * 60);
      print('');
    } catch (e) {
      print('❌ Error initializing demo accounts: $e');
    }
  }

  /// Clear all data (untuk reset/testing)
  static Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('users');
      await prefs.remove('current_user');
      await prefs.remove('current_role');
      print('✅ All data cleared');
    } catch (e) {
      print('❌ Error clearing data: $e');
    }
  }
}
