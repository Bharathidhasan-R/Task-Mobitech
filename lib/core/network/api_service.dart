import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'api_client.dart';

class ApiService {

  static final ApiService _genericApiService = ApiService._internal();
  static const String hiveBox = 'itemsDB';

  factory ApiService() => _genericApiService;

  ApiService._internal();

  // -------------------------
  // GET TOKEN FROM HIVE
  // -------------------------
  Future<String> _getToken() async {
    try {
      final box = await Hive.openBox(hiveBox);
      final token = box.get('token', defaultValue: '');
      return token;
    } catch (e) {
      debugPrint('Error getting token: $e');
      return '';
    }
  }

  // -------------------------
  // GET METHOD
  // -------------------------
  Future<Response> get({required String endpoint}) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: false);
    return apiClient.get(endpoint);
  }

  // -------------------------
  // FORM DATA METHOD (with optional file)
  // -------------------------
  Future<Response> formData({
    required String endpoint,
    required Map<String, dynamic> queryParameters,
    File? file,
    String? filename,
  }) async {
    debugPrint('request/////');
    debugPrint(queryParameters.toString());

    var documentFormData = <String, dynamic>{};
    queryParameters.forEach((k, v) {
      documentFormData[k] = v;
    });

    var formData = FormData.fromMap(documentFormData);
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers["Content-Type"] = "multipart/form-data";
    apiClient.options.headers = await getHeaders();

    return apiClient.post(endpoint, data: formData);
  }

  // -------------------------
  // POST METHOD — supports FormData or raw JSON
  // -------------------------
  Future<Response> post({
    required String endpoint,
    required Map<String, dynamic> queryParameters,
    bool isFormData = true,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: isFormData);
    return apiClient.post(
      endpoint,
      data: isFormData ? FormData.fromMap(queryParameters) : queryParameters,
    );
  }

  // -------------------------
  // MULTIPART POST (image/file upload)
  // -------------------------
  Future<Response> postMultipart({
    required String endpoint,
    required FormData formData,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: true);

    return apiClient.post(
      endpoint,
      data: formData,
      options: Options(
        contentType: "multipart/form-data",
      ),
    );
  }

  // -------------------------
  // PUT METHOD — supports FormData or raw JSON
  // -------------------------
  Future<Response> put({
    required String endpoint,
    required Map<String, dynamic> queryParameters,
    bool isFormData = false,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: isFormData);
    return apiClient.put(
      endpoint,
      data: isFormData ? FormData.fromMap(queryParameters) : queryParameters,
    );
  }

  // -------------------------
  // MULTIPART PUT (update with file/image)
  // -------------------------
  Future<Response> putMultipart({
    required String endpoint,
    required FormData formData,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: true);

    return apiClient.put(
      endpoint,
      data: formData,
      options: Options(
        contentType: "multipart/form-data",
      ),
    );
  }

  // -------------------------
  // PATCH METHOD — supports FormData or raw JSON
  // -------------------------
  Future<Response> patch({
    required String endpoint,
    required Map<String, dynamic> queryParameters,
    bool isFormData = false,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: isFormData);
    return apiClient.patch(
      endpoint,
      data: isFormData ? FormData.fromMap(queryParameters) : queryParameters,
    );
  }

  // -------------------------
  // MULTIPART PATCH (partial update with file/image)
  // -------------------------
  Future<Response> patchMultipart({
    required String endpoint,
    required FormData formData,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: true);

    return apiClient.patch(
      endpoint,
      data: formData,
      options: Options(
        contentType: "multipart/form-data",
      ),
    );
  }

  // -------------------------
  // DELETE METHOD — supports FormData or raw JSON (optional body)
  // -------------------------
  Future<Response> delete({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    bool isFormData = false,
  }) async {
    var apiClient = await ApiClient().getApiClient();
    apiClient.options.headers = await getHeaders(isMultipart: isFormData);
    return apiClient.delete(
      endpoint,
      data: queryParameters == null
          ? null
          : (isFormData ? FormData.fromMap(queryParameters) : queryParameters),
    );
  }

  // -------------------------
  // HEADERS WITH DYNAMIC TOKEN
  // -------------------------
  Future<Map<String, dynamic>> getHeaders({bool isMultipart = false}) async {
    final token = await _getToken();

    return {
      "Content-Type": isMultipart ? "multipart/form-data" : "application/json",
      "X-Source": "mobile-app",
      if (token.isNotEmpty) "Authorization": "Bearer $token",
    };
  }
}