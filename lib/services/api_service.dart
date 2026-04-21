import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';

class ApiService {
  static const _tokenKey = 'thambioru_token';
  static const _userKey = 'thambioru_user';


  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> _get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 10));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> _post(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _headers(),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> _put(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _headers(),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> _patch(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _headers(),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // ignore: unused_element - will be used for future features
  static Future<Map<String, dynamic>> _delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 10));
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> sendOTP(String phone) async {
    try {
      return await _post(ApiConfig.sendOtp, {'phone': phone});
    } catch (e) {
      return {'success': false, 'message': 'Failed to connect to server: \${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> verifyOTP(String phone, String otp) async {
    try {
      final data = await _post(ApiConfig.verifyOtp, {'phone': phone, 'otp': otp});
      if (data['success'] == true && data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, data['token']);
        await prefs.setString(_userKey, jsonEncode(data['user']));
      }
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Network error: \${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> devLogin(String phone) async {
    try {
      final data = await _post(ApiConfig.devLogin, {'phone': phone});
      if (data['success'] == true && data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, data['token']);
        await prefs.setString(_userKey, jsonEncode(data['employee']));
      }
      return data;
    } catch (_) {
      return {'success': false, 'message': 'Login failed'};
    }
  }

  static Future<Map<String, dynamic>> loginWithEmail(String email, String password) async {
    try {
      final data = await _post(ApiConfig.employeeLogin, {'email': email, 'password': password});
      if (data['success'] == true && data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, data['token']);
        await prefs.setString(_userKey, jsonEncode(data['employee']));
      }
      return data;
    } catch (_) {
      return {'success': false, 'message': 'Login failed'};
    }
  }

  static Future<void> logoutUser() async {
    try { await _post(ApiConfig.logout, {}); } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  static Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(_userKey);
    if (userStr != null) {
      return AppUser.fromJson(jsonDecode(userStr));
    }
    return null;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }



  static Future<List<Order>> getActiveOrders() async {
    try {
      final data = await _get(ApiConfig.activeOrders);
      if (data['success'] == true && data['data'] != null) {
        return (data['data'] as List)
            .map((o) => Order.fromJson(o as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<Order>> getHistoryOrders({int page = 1, int limit = 20}) async {
    try {
      final data = await _get('${ApiConfig.historyOrders}?page=$page&limit=$limit');
      if (data['success'] == true && data['data'] != null) {
        return (data['data'] as List)
            .map((o) => Order.fromJson(o as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<Map<String, dynamic>> acceptOrder(String orderId) async {
    return await _post('${ApiConfig.orders}/$orderId/accept', {});
  }

  static Future<Map<String, dynamic>> updateOrderStatus(String orderId, String status) async {
    return await _patch('${ApiConfig.orders}/$orderId/status', {'status': status});
  }


  static Future<Map<String, dynamic>> addFavorite(String menuItemId) async {
    return {'success': true}; 
  }

  static Future<Map<String, dynamic>> removeFavorite(String menuItemId) async {
    return {'success': true};
  }



  static Future<Map<String, dynamic>> getShiftInfo() async {
    return await _get(ApiConfig.shift);
  }

  static Future<Map<String, dynamic>> returnToHQ() async {
    return await _post(ApiConfig.returnHq, {});
  }

  static Future<Map<String, dynamic>> getProfile() async {
    return await _get(ApiConfig.profile);
  }

  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> updateData) async {
    return await _put(ApiConfig.profile, updateData);
  }

  static Future<Map<String, dynamic>> updateStatus(String status) async {
    return await _patch(ApiConfig.status, {'status': status}); // status = 'online' | 'offline'
  }

  static Future<Map<String, dynamic>> getStats() async {
    return await _get(ApiConfig.stats);
  }

  static Future<int> getRefillTimerMinutes() async {
    try {
      final data = await _get(ApiConfig.refillTimer);
      if (data['success'] == true && data['data'] != null) {
        return data['data']['minutes'] ?? 120;
      }
    } catch (_) {}
    return 120; // Default 2 hours
  }

  static Future<bool> checkHealth() async {
    final data = await _get(ApiConfig.health);
    return data['success'] == true;
  }
}
