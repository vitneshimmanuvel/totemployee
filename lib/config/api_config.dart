import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  
  // Use localhost for Web, and 10.0.2.2 for Android Emulator
  static String get baseUrl => kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000';
  
 
  static const String sendOtp = '/api/auth/send-otp';
  static const String verifyOtp = '/api/auth/verify-otp';
  static const String devLogin = '/api/auth/dev-employee-login';
  static const String employeeLogin = '/api/auth/employee/login';
  static const String logout = '/api/auth/logout';
  
  
  static const String orders = '/api/orders';
  static const String activeOrders = '/api/orders/active';
  static const String historyOrders = '/api/orders/history';
  
 
  static const String profile = '/api/employees/profile';
  static const String status = '/api/employees/status';
  static const String location = '/api/employees/location';
  static const String stats = '/api/employees/stats';
  static const String shift = '/api/employees/shift';
  static const String returnHq = '/api/employees/return-hq';
  
  // Settings
  static const String settings = '/api/settings';
  static const String refillTimer = '/api/settings/refill-timer';

  static const String health = '/api/health';
}
