class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://data.raomtech.com';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
