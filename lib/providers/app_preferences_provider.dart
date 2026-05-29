import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferencesProvider extends ChangeNotifier {
  String _selectedLanguage = "English";
  String _selectedCurrency = "LKR (Rs)";
  bool _useBiometrics = false;
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  // Conversion rates (Base: LKR)
  final Map<String, double> _rates = {
    "LKR (Rs)": 1.0,
    "USD (\$)": 0.0034,
    "MYR (RM)": 0.016,
    "EUR (€)": 0.0031,
    "GBP (£)": 0.0027,
  };

  String get selectedLanguage => _selectedLanguage;
  String get selectedCurrency => _selectedCurrency;
  bool get useBiometrics => _useBiometrics;

  // Initialize shared preferences and load saved settings
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _selectedLanguage = _prefs.getString('language') ?? "English";
    _selectedCurrency = _prefs.getString('currency') ?? "LKR (Rs)";
    _useBiometrics = _prefs.getBool('useBiometrics') ?? false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _selectedLanguage = language;
    if (_isInitialized) {
      await _prefs.setString('language', language);
    }
    notifyListeners();
  }

  Future<void> setCurrency(String currency) async {
    _selectedCurrency = currency;
    if (_isInitialized) {
      await _prefs.setString('currency', currency);
    }
    notifyListeners();
  }

  Future<void> setUseBiometrics(bool value) async {
    _useBiometrics = value;
    if (_isInitialized) {
      await _prefs.setBool('useBiometrics', value);
    }
    notifyListeners();
  }

  // Convert a price from LKR to the selected currency
  double convertPrice(double priceInLkr) {
    double rate = _rates[_selectedCurrency] ?? 1.0;
    return priceInLkr * rate;
  }

  // Format price with symbol
  String formatPrice(double priceInLkr) {
    double converted = convertPrice(priceInLkr);
    String symbol = getCurrencySymbol();

    return "$symbol ${converted.toStringAsFixed(2)}";
  }

  // Get currency symbol for easy access
  String getCurrencySymbol() {
    switch (_selectedCurrency) {
      case "USD (\$)":
        return "\$";
      case "MYR (RM)":
        return "RM";
      case "EUR (€)":
        return "€";
      case "GBP (£)":
        return "£";
      case "LKR (Rs)":
        return "Rs";
      default:
        return "\$";
    }
  }

  // Get currency code for API calls if needed
  String getCurrencyCode() {
    switch (_selectedCurrency) {
      case "USD (\$)":
        return "USD";
      case "MYR (RM)":
        return "MYR";
      case "EUR (€)":
        return "EUR";
      case "GBP (£)":
        return "GBP";
      case "LKR (Rs)":
        return "LKR";
      default:
        return "USD";
    }
  }
}
