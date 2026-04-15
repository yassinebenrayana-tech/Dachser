import 'package:dio/dio.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api.dachser.example.com',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (error, handler) {
        return handler.next(error);
      },
    ));
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  Future<Response> login(String email, String password) async {
    return await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> getDossiers() async {
    return await _dio.get('/dossiers');
  }

  Future<Response> getDossierById(String id) async {
    return await _dio.get('/dossiers/$id');
  }

  Future<Response> createDossier(Map<String, dynamic> data) async {
    return await _dio.post('/dossiers', data: data);
  }

  Future<Response> updateDossier(String id, Map<String, dynamic> data) async {
    return await _dio.put('/dossiers/$id', data: data);
  }

  Future<Response> deleteDossier(String id) async {
    return await _dio.delete('/dossiers/$id');
  }

  Future<Response> uploadDocument(String dossierId, String filePath, String type) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'type': type,
      'dossier_id': dossierId,
    });
    return await _dio.post('/documents/upload', data: formData);
  }

  Future<Response> getMessages(String dossierId) async {
    return await _dio.get('/dossiers/$dossierId/messages');
  }

  Future<Response> sendMessage(String dossierId, String contenu) async {
    return await _dio.post('/dossiers/$dossierId/messages', data: {
      'contenu': contenu,
    });
  }

  Future<Response> getAlertes() async {
    return await _dio.get('/alertes');
  }
}
