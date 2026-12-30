import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/user.dart';
import '../models/sensor.dart';
import '../models/laporan.dart';
import '../services/api_service.dart';
import '../services/local_db.dart';

class AppProvider extends ChangeNotifier {
  final api=ApiService(); final db=LocalDb.instance;
  User? user; String? token;
  List<Sensor> sensorsList=[]; List<Laporan> reportsList=[];
  bool dark=false, online=true, loading=false, initialized=false;
  DateTime? lastSync;
  StreamSubscription? _connection;
  bool get isAdmin => user?.role=='admin';

  Future<void> init() async {
    dark=await db.getTheme();
    final session=await db.getSession();
    if(session!=null) {
      token=session['token'] as String?;
      user=User.fromJson(Map<String,dynamic>.from(session['user']));
      api.token=token;
    }
    sensorsList=await db.getSensors(); reportsList=await db.getReports();
    _connection=Connectivity().onConnectivityChanged.listen((results) {
      online=results.any((r)=>r!=ConnectivityResult.none);
      notifyListeners();
      if(online && token!=null) sync();
    });
    final current=await Connectivity().checkConnectivity();
    online=current.any((r)=>r!=ConnectivityResult.none);
    initialized=true; notifyListeners();
    if(online && token!=null) await sync();
  }

  Future<void> login(String email,String password) async {
    final result=await api.login(email,password);
    final data=result['data'] is Map ? Map<String,dynamic>.from(result['data']) : result;
    final u=data['user'] is Map ? Map<String,dynamic>.from(data['user']) : data;
    token=(data['token']??result['token'])?.toString();
    if(token==null) throw ApiException('Token tidak ditemukan pada response login.');
    user=User.fromJson(u); api.token=token;
    await db.saveSession(token!,user!.toJson());
    notifyListeners();
    await sync();
  }
  Future<void> register(String n,String e,String p,String c)=>api.register(n,e,p,c);
  Future<void> logout() async {
    if(online && token!=null) { try { await api.logout(); } catch (_) {} }
    token=null; user=null; api.token=null; sensorsList=[]; reportsList=[];
    await db.clearSession(); await db.clearUserData(); notifyListeners();
  }
  Future<void> sync() async {
    if(!online) return;
    try {
      if(token!=null) {
        sensorsList=await api.sensors();
        reportsList=await api.reports();
        await db.saveSensors(sensorsList); await db.saveReports(reportsList);
        lastSync=DateTime.now();
        notifyListeners();
      }
    } on ApiException catch(e) {
      if(e.status==401) await logout();
      rethrow;
    }
  }
  Future<void> loadSensors({String search=''}) async {
    sensorsList=await db.getSensors(); notifyListeners();
    if(online) {
      final data=await api.sensors(search); sensorsList=data;
      await db.saveSensors(data); lastSync=DateTime.now(); notifyListeners();
    } else if(search.isNotEmpty) {
      sensorsList=sensorsList.where((s)=>s.namaSensor.toLowerCase().contains(search.toLowerCase())).toList();
      notifyListeners();
    }
  }
  Future<void> saveSensor({int? id,required String name,required String type,
    required String location,String? description,int? threshold}) async {
    if(!online) throw ApiException('Perubahan hanya dapat dilakukan saat online.');
    final data={'nama_sensor':name,'jenis_sensor':type,'lokasi_lahan':location,
      'deskripsi':description,'ambang_batas':threshold};
    if(id==null) await api.createSensor(data); else await api.updateSensor(id,data);
    await loadSensors();
  }
  Future<void> removeSensor(int id) async {
    if(!online) throw ApiException('Perubahan hanya dapat dilakukan saat online.');
    await api.deleteSensor(id); await loadSensors();
  }
  Future<void> loadReports() async {
    reportsList=await db.getReports(); notifyListeners();
    if(online) { reportsList=await api.reports(); await db.saveReports(reportsList); notifyListeners(); }
  }
  Future<void> removeReport(int id) async {
    if(!online) throw ApiException('Perubahan hanya dapat dilakukan saat online.');
    await api.deleteReport(id); await loadReports();
  }
  Future<void> toggleTheme() async { dark=!dark; await db.setTheme(dark); notifyListeners(); }
  @override void dispose(){_connection?.cancel();super.dispose();}
}
