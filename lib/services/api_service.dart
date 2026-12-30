import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/sensor.dart';
import '../models/laporan.dart';

class ApiException implements Exception {
  final int? status; final String message;
  ApiException(this.message, [this.status]);
  @override String toString()=>message;
}

class ApiService {
  String? token;
  Map<String,String> get _headers => {
    'Accept':'application/json',
    if (token != null) 'Authorization':'Bearer $token',
  };
  Uri _uri(String path, [Map<String,String>? q]) =>
    Uri.parse('${ApiConfig.baseUrl}$path').replace(queryParameters:q);

  dynamic _decode(http.Response r) {
    dynamic body;
    try { body=jsonDecode(r.body); } catch (_) { body={}; }
    if (r.statusCode >= 200 && r.statusCode < 300) return body;
    final msg = body is Map ? (body['message'] ?? body['error']) : null;
    switch(r.statusCode) {
      case 401: throw ApiException(msg?.toString() ?? 'Login gagal atau sesi habis (401).',401);
      case 403: throw ApiException(msg?.toString() ?? 'Anda tidak memiliki hak akses (403).',403);
      case 404: throw ApiException(msg?.toString() ?? 'Data tidak ditemukan (404).',404);
      case 409: throw ApiException(msg?.toString() ?? 'Email sudah terdaftar (409).',409);
      case 422:
        final errors=body is Map ? body['errors'] : null;
        throw ApiException(errors is Map ? errors.values.expand((e)=>e is List?e:[e]).join('\\n') :
          (msg?.toString() ?? 'Validasi gagal (422).'),422);
      default: throw ApiException(msg?.toString() ?? 'Server error ${r.statusCode}.',r.statusCode);
    }
  }
  Future<dynamic> _get(String path,{Map<String,String>? query}) async {
    try { return _decode(await http.get(_uri(path,query),headers:_headers).timeout(ApiConfig.timeout)); }
    on ApiException { rethrow; } on Exception { throw ApiException('Gagal terhubung ke server. Periksa jaringan dan alamat API.'); }
  }
  Future<dynamic> _send(String method,String path,{Map<String,dynamic>? body}) async {
    try {
      final uri=_uri(path); final headers={..._headers,'Content-Type':'application/json'};
      late http.Response r;
      if(method=='POST') r=await http.post(uri,headers:headers,body:jsonEncode(body)).timeout(ApiConfig.timeout);
      else if(method=='PATCH') r=await http.patch(uri,headers:headers,body:jsonEncode(body)).timeout(ApiConfig.timeout);
      else r=await http.delete(uri,headers:_headers).timeout(ApiConfig.timeout);
      return _decode(r);
    } on ApiException { rethrow; } on Exception { throw ApiException('Gagal terhubung ke server.'); }
  }
  Map<String,dynamic> _map(dynamic x) {
    if (x is Map<String,dynamic>) return x;
    if (x is Map) return Map<String,dynamic>.from(x);
    return {};
  }
  List<dynamic> _items(dynamic x) {
    if (x is List) return x;
    final m=_map(x); final d=m['data'];
    if (d is List) return d;
    if (d is Map && d['data'] is List) return d['data'];
    return [];
  }

  Future<Map<String,dynamic>> login(String email,String password) async =>
    _map(_decode(await http.post(_uri('/login'),headers:{'Accept':'application/json'},
      body:{'email':email,'password':password}).timeout(ApiConfig.timeout)));
  Future<void> register(String name,String email,String password,String confirm) async {
    _decode(await http.post(_uri('/register'),headers:{'Accept':'application/json'},
      body:{'name':name,'email':email,'password':password,'password_confirmation':confirm}).timeout(ApiConfig.timeout));
  }
  Future<void> logout() async { await _send('POST','/logout',body:{}); }
  Future<List<Sensor>> sensors([String search='']) async =>
    _items(await _get('/sensor',query:search.isEmpty?null:{'search':search}))
      .map((e)=>Sensor.fromJson(_map(e))).toList();
  Future<Sensor> sensor(int id) async {
    final m=_map(await _get('/sensor/$id')); final d=m['data']??m;
    return Sensor.fromJson(_map(d));
  }
  Future<void> createSensor(Map<String,dynamic> data) async { await _send('POST','/sensor',body:data); }
  Future<void> updateSensor(int id,Map<String,dynamic> data) async { await _send('PATCH','/sensor/$id',body:data); }
  Future<void> deleteSensor(int id) async { await _send('DELETE','/sensor/$id'); }
  Future<List<Laporan>> reports() async =>
    _items(await _get('/laporan')).map((e)=>Laporan.fromJson(_map(e))).toList();

  Future<void> submitReport(int sensorId,String description,File file) async {
    final req=http.MultipartRequest('POST',_uri('/laporan'));
    req.headers.addAll(_headers);
    req.fields['sensor_id']='$sensorId';
    req.fields['deskripsi_laporan']=description;
    req.files.add(await http.MultipartFile.fromPath('file_bukti',file.path));
    final streamed=await req.send().timeout(ApiConfig.timeout);
    _decode(await http.Response.fromStream(streamed));
  }
  Future<void> updateReport(int id,int sensorId,String description,File? file) async {
    final req=http.MultipartRequest('POST',_uri('/laporan/$id'));
    req.headers.addAll(_headers);
    req.fields['_method']='PATCH'; req.fields['sensor_id']='$sensorId';
    req.fields['deskripsi_laporan']=description;
    if(file!=null) req.files.add(await http.MultipartFile.fromPath('file_bukti',file.path));
    final streamed=await req.send().timeout(ApiConfig.timeout);
    _decode(await http.Response.fromStream(streamed));
  }
  Future<void> deleteReport(int id) async { await _send('DELETE','/laporan/$id'); }
}
