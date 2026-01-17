import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'storage_service.dart';
import '../models/person.dart';
import '../models/debt.dart';
import '../models/currency.dart';

class ApiService {
  static const String baseUrl =
      'https://debt-tracker-api.sagariyer710.workers.dev';
  static const int maxRetries = 3;
  static const Duration timeout = Duration(seconds: 15);

  // Helper to build headers with auth token
  static Future<Map<String, String>> _getHeaders() async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Generic request handler with retry logic
  static Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    int retries = 0;

    while (retries < maxRetries) {
      try {
        final headers = await _getHeaders();
        Uri uri = Uri.parse('$baseUrl$endpoint');

        if (queryParams != null && queryParams.isNotEmpty) {
          uri = uri.replace(queryParameters: queryParams);
        }

        http.Response response;

        switch (method.toUpperCase()) {
          case 'GET':
            response = await http.get(uri, headers: headers).timeout(timeout);
            break;
          case 'POST':
            response = await http
                .post(
                  uri,
                  headers: headers,
                  body: body != null ? jsonEncode(body) : null,
                )
                .timeout(timeout);
            break;
          case 'PUT':
            response = await http
                .put(
                  uri,
                  headers: headers,
                  body: body != null ? jsonEncode(body) : null,
                )
                .timeout(timeout);
            break;
          case 'DELETE':
            response = await http
                .delete(uri, headers: headers)
                .timeout(timeout);
            break;
          default:
            throw Exception('Unsupported HTTP method: $method');
        }

        if (response.statusCode >= 200 && response.statusCode < 300) {
          if (response.body.isEmpty) return {};
          return jsonDecode(response.body);
        } else if (response.statusCode == 401) {
          throw Exception('Unauthorized');
        } else if (response.statusCode >= 500) {
          retries++;
          await Future.delayed(Duration(milliseconds: 1000 * retries));
          continue;
        } else {
          final error = jsonDecode(response.body);
          throw Exception(
            error['error'] ?? error['message'] ?? 'Request failed',
          );
        }
      } on SocketException {
        retries++;
        if (retries >= maxRetries) {
          throw Exception(
            'Network connection issue. Please check your connection.',
          );
        }
        await Future.delayed(Duration(milliseconds: 1000 * retries));
      } catch (e) {
        if (retries >= maxRetries - 1 ||
            e.toString().contains('Unauthorized') ||
            !e.toString().contains('timeout')) {
          rethrow;
        }
        retries++;
        await Future.delayed(Duration(milliseconds: 1000 * retries));
      }
    }

    throw Exception('Request failed after $maxRetries retries');
  }

  // ==================== AUTH ====================

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await _request(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    return response;
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await _request(
      'POST',
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    return response;
  }

  // ==================== PEOPLE ====================

  static Future<List<Person>> getPeople() async {
    final response = await _request('GET', '/people');
    final List<dynamic> data = response is List ? response : [];
    return data.map((json) => Person.fromJson(json)).toList();
  }

  static Future<Person> createPerson(
    String name, {
    String? email,
    String? phone,
  }) async {
    final response = await _request(
      'POST',
      '/people',
      body: {
        'name': name,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
      },
    );
    return Person.fromJson(response);
  }

  static Future<void> deletePerson(int id) async {
    await _request('DELETE', '/people/$id');
  }

  // ==================== DEBTS ====================

  static Future<List<Debt>> getDebts({
    String? personId,
    String? status,
    String? type,
    bool? recurring,
  }) async {
    final queryParams = <String, String>{};
    if (personId != null) queryParams['person'] = personId;
    if (status != null) queryParams['status'] = status;
    if (type != null) queryParams['type'] = type;
    if (recurring != null) queryParams['recurring'] = recurring.toString();

    final response = await _request('GET', '/debts', queryParams: queryParams);
    final List<dynamic> data = response is List ? response : [];
    return data.map((json) => Debt.fromJson(json)).toList();
  }

  static Future<Debt> getDebtById(int id) async {
    final response = await _request('GET', '/debts/$id');
    return Debt.fromJson(response);
  }

  static Future<Debt> createDebt({
    required int personId,
    required String description,
    required double amount,
    required int currencyId,
    required bool isGiven,
    required String startDate,
    String? endDate,
    String? recurringType,
    int? recurringInterval,
  }) async {
    final response = await _request(
      'POST',
      '/debts',
      body: {
        'personId': personId,
        'description': description,
        'amount': amount,
        'currencyId': currencyId,
        'isGiven': isGiven,
        'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
        if (recurringType != null) 'recurringType': recurringType,
        if (recurringInterval != null) 'recurringInterval': recurringInterval,
      },
    );
    return Debt.fromJson(response);
  }

  static Future<void> deleteDebt(int id) async {
    await _request('DELETE', '/debts/$id');
  }

  static Future<void> markDebtAsPaid(int id) async {
    await _request('PUT', '/debts/$id/mark-paid');
  }

  static Future<void> addPayment(
    int debtId,
    double amount,
    String paymentDate, {
    String? notes,
  }) async {
    await _request(
      'POST',
      '/debts/$debtId/payments',
      body: {
        'amount': amount,
        'paymentDate': paymentDate,
        if (notes != null) 'notes': notes,
      },
    );
  }

  // ==================== CURRENCIES ====================

  static Future<List<Currency>> getCurrencies() async {
    final response = await _request('GET', '/currencies');
    final List<dynamic> data = response is List ? response : [];
    return data.map((json) => Currency.fromJson(json)).toList();
  }
}
