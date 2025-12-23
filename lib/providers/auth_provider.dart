import 'package:flutter/material.dart';
import 'package:shop_app/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:shop_app/models/User.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  String? _token;
  bool _isLoading = false;
  String? _error;

  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null;
  User? _user;
  User? get user => _user;
  bool _needsOtpForPhone = false;
  bool get needsOtpForPhone => _needsOtpForPhone;

  // Temporary storage for multi-step registration
  Map<String, dynamic> _registrationData = {};
  Map<String, dynamic> get registrationData => _registrationData;

  void setRegistrationBasicInfo(String email, String password) {
    _registrationData['email'] = email;
    _registrationData['password'] = password;
  }

  AuthProvider(this._authService);

  Future<bool> prepareRegistration(Map<String, dynamic> fullData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _registrationData.addAll(fullData);
      await _authService.register(_registrationData); // Sends all data to get OTP
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _handleError(dynamic e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return "Connection timeout. Please check your internet or if the server is running.";
      }
      if (e.type == DioExceptionType.connectionError) {
        return "Cannot connect to server. Please make sure the backend is active.";
      }
      
      if (e.response != null && e.response!.data != null) {
        if (e.response!.data is Map && e.response!.data['error'] != null) {
          return e.response!.data['error'];
        }
      }
      return e.message ?? "Connection Error";
    }
    return e.toString();
  }

  Future<bool> finalizeRegistration(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final email = _registrationData['email'];
      final data = await _authService.verifyOtp(email, otp);
      
      // Auto login after success
      if (data['success'] == true) {
        return await login(_registrationData['email'], _registrationData['password']);
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _authService.login(email, password);
      _token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      
      // Fetch user profile immediately after login
      final profileData = await _authService.getProfile(_token!);
      _user = User.fromJson(profileData);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('token')) {
      _token = prefs.getString('token');
      try {
        final profileData = await _authService.getProfile(_token!);
        _user = User.fromJson(profileData);
      } catch (e) {
        _token = null;
        await prefs.remove('token');
      }
      notifyListeners();
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.forgotPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUserProfile(Map<String, dynamic> data) async {
    if (_token == null) return false;
    _isLoading = true;
    _error = null;
    _needsOtpForPhone = false;
    notifyListeners();

    try {
      final response = await _authService.updateProfile(_token!, data);
      
      if (response['status'] == 'OTP_REQUIRED') {
        _needsOtpForPhone = true;
        _isLoading = false;
        notifyListeners();
        return true; // We return true to indicate the initial call succeeded (OTP sent)
      }

      _user = User.fromJson(response);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> finalizePhoneUpdate(String otp) async {
    if (_token == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.verifyPhoneUpdate(_token!, otp);
      _user = User.fromJson(response);
      _needsOtpForPhone = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> uploadProfilePicture(String filePath) async {
    if (_token == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.uploadProfilePicture(_token!, filePath);
      _user = User.fromJson(response);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _handleError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
