class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  static const String products = '/products';

  static const int pageSize = 20;

  static String productDetails(int id) => '/products/$id';
}
