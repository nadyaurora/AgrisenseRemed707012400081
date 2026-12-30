import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';
import 'sensor_pages.dart';
import 'report_pages.dart';
import 'auth_pages.dart';

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  int index=0;
  final pages=const [DashboardTab(),SensorListPage(),ReportListPage(),ProfileTab()];
  @override Widget build(BuildContext context) {
    final app=context.watch<AppProvider>();
    return Scaffold(appBar:AppBar(title:const Text('AgriSense – Monitoring Sensor Pertanian Kabupaten Bandung'),
      actions:[IconButton(tooltip:'Mode terang/gelap',onPressed:app.toggleTheme,icon:Icon(app.dark?Icons.light_mode:Icons.dark_mode))]),
      body:Column(children:[const OfflineBanner(),Expanded(child:pages[index])]),
      bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),
        destinations:const [NavigationDestination(icon:Icon(Icons.dashboard),label:'Dashboard'),NavigationDestination(icon:Icon(Icons.sensors),label:'Sensor'),NavigationDestination(icon:Icon(Icons.assignment),label:'Laporan'),NavigationDestination(icon:Icon(Icons.person),label:'Profil')]));
  }
}
class DashboardTab extends StatelessWidget { const DashboardTab({super.key}); @override Widget build(BuildContext context) {
  final a=context.watch<AppProvider>();
  return RefreshIndicator(onRefresh:()=>a.sync(),child:ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text('Halo, ${a.user?.name??'Pengguna'}'),subtitle:Text(a.user?.role??''))),
    Row(children:[_stat('Sensor',a.sensorsList.length,Icons.sensors),const SizedBox(width:12),_stat('Laporan',a.reportsList.length,Icons.assignment)]),
    const SizedBox(height:18),Text('Ringkasan',style:Theme.of(context).textTheme.titleLarge),
    if(a.reportsList.isEmpty) const Padding(padding:EdgeInsets.all(16),child:Text('Belum ada laporan tersimpan.'))
    else ...a.reportsList.take(5).map((r)=>Card(child:ListTile(title:Text(r.sensor?.namaSensor??'Sensor #${r.sensorId}'),subtitle:Text(r.deskripsiLaporan,maxLines:2,overflow:TextOverflow.ellipsis))))
  ]));
}}
Widget _stat(String label,int value,IconData icon)=>Expanded(child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[Icon(icon,size:28),Text('$value',style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),Text(label)]))));
class ProfileTab extends StatelessWidget { const ProfileTab({super.key}); @override Widget build(BuildContext context) {
  final a=context.watch<AppProvider>();
  return ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:ListTile(leading:const Icon(Icons.account_circle,size:42),title:Text(a.user?.name??''),subtitle:Text('${a.user?.email??''} • ${a.user?.role??''}'))),
    ListTile(leading:const Icon(Icons.wifi),title:Text(a.online?'Online':'Offline'),subtitle:Text('Sinkronisasi terakhir: ${a.lastSync?.toLocal()??'Belum ada'}')),
    FilledButton.icon(onPressed:()async{await a.logout();if(context.mounted)Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const LoginPage()),(_)=>false);},icon:const Icon(Icons.logout),label:const Text('Logout'))
  ]);
}}
