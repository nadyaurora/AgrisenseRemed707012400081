import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class SensorListPage extends StatefulWidget { const SensorListPage({super.key}); @override State<SensorListPage> createState()=>_SensorListPageState(); }
class _SensorListPageState extends State<SensorListPage> {
  final search=TextEditingController(); bool busy=false;
  Future<void> load() async {setState(()=>busy=true);try{await context.read<AppProvider>().loadSensors(search:search.text.trim());}catch(e){if(mounted)message(context,e.toString(),error:true);}finally{if(mounted)setState(()=>busy=false);}}
  @override void initState(){super.initState();WidgetsBinding.instance.addPostFrameCallback((_)=>load());}
  @override Widget build(BuildContext context) {
    final a=context.watch<AppProvider>();
    return Column(children:[
      Padding(padding:const EdgeInsets.all(12),child:TextField(controller:search,onSubmitted:(_)=>load(),decoration:InputDecoration(hintText:'Cari nama sensor, jenis, atau lokasi lahan',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(onPressed:load,icon:const Icon(Icons.search)),border:const OutlineInputBorder()))),
      Expanded(child:RefreshIndicator(onRefresh:load,child:busy&&a.sensorsList.isEmpty?const Center(child:CircularProgressIndicator()):a.sensorsList.isEmpty?const Center(child:Text('Belum ada data sensor')):ListView.builder(padding:const EdgeInsets.all(12),itemCount:a.sensorsList.length,itemBuilder:(c,i){
        final s=a.sensorsList[i];return Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.sensors)),title:Text(s.namaSensor),subtitle:Text('${s.jenisSensor} • ${s.lokasiLahan}\\nAmbang batas: ${s.ambangBatas??'-'}'),isThreeLine:true,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SensorDetailPage(sensor:s))),trailing:a.isAdmin?PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')await Navigator.push(context,MaterialPageRoute(builder:(_)=>SensorFormPage(sensor:s)));if(v=='delete'){final ok=await _confirm(context);if(ok)try{await a.removeSensor(s.id);}catch(e){if(context.mounted)message(context,e.toString(),error:true);}}},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Ubah')),PopupMenuItem(value:'delete',child:Text('Hapus'))]):null));}))),
      if(a.isAdmin)Padding(padding:const EdgeInsets.all(12),child:FloatingActionButton.extended(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SensorFormPage())),icon:const Icon(Icons.add),label:const Text('Tambah Sensor')))
    ]);
  }
}
Future<bool> _confirm(BuildContext c) async => await showDialog<bool>(context:c,builder:(_)=>AlertDialog(title:const Text('Hapus sensor?'),content:const Text('Data akan dihapus dari server.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus'))]))??false;
class SensorDetailPage extends StatelessWidget { final Sensor sensor; const SensorDetailPage({super.key,required this.sensor}); @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Detail Sensor')),body:ListView(padding:const EdgeInsets.all(18),children:[
  Text(sensor.namaSensor,style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:12),
  for(final row in [('Jenis sensor',sensor.jenisSensor),('Lokasi lahan',sensor.lokasiLahan),('Deskripsi',sensor.deskripsi??'-'),('Ambang batas','${sensor.ambangBatas??'-'}'),('Dibuat',sensor.createdAt)])
    Card(child:ListTile(title:Text(row.$1),subtitle:Text(row.$2)))
]));}
class SensorFormPage extends StatefulWidget { final Sensor? sensor; const SensorFormPage({super.key,this.sensor}); @override State<SensorFormPage> createState()=>_SensorFormPageState(); }
class _SensorFormPageState extends State<SensorFormPage> {
  late final name=TextEditingController(text:widget.sensor?.namaSensor??''),location=TextEditingController(text:widget.sensor?.lokasiLahan??''),desc=TextEditingController(text:widget.sensor?.deskripsi??''),threshold=TextEditingController(text:widget.sensor?.ambangBatas?.toString()??'');
  String type='kelembapan tanah'; bool busy=false;
  @override void initState(){super.initState();type=widget.sensor?.jenisSensor??type;}
  Future<void> save() async {
    if(name.text.trim().isEmpty||location.text.trim().isEmpty){message(context,'Nama sensor dan lokasi wajib diisi.',error:true);return;}
    if(threshold.text.isNotEmpty&&int.tryParse(threshold.text)==null){message(context,'Ambang batas harus berupa angka.',error:true);return;}
    setState(()=>busy=true);
    try{await context.read<AppProvider>().saveSensor(id:widget.sensor?.id,name:name.text.trim(),type:type,location:location.text.trim(),description:desc.text.trim(),threshold:int.tryParse(threshold.text));if(mounted){message(context,'Sensor berhasil disimpan.');Navigator.pop(context);}}
    catch(e){if(mounted)message(context,e.toString(),error:true);}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.sensor==null?'Tambah Sensor':'Ubah Sensor')),body:ListView(padding:const EdgeInsets.all(18),children:[
    TextField(controller:name,decoration:const InputDecoration(labelText:'Nama sensor',border:OutlineInputBorder())),
    const SizedBox(height:12),DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'Jenis sensor',border:OutlineInputBorder()),items:['kelembapan tanah','suhu','pH','curah hujan'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>type=v??type)),
    const SizedBox(height:12),TextField(controller:location,decoration:const InputDecoration(labelText:'Lokasi lahan',border:OutlineInputBorder())),
    const SizedBox(height:12),TextField(controller:desc,decoration:const InputDecoration(labelText:'Deskripsi',border:OutlineInputBorder())),
    const SizedBox(height:12),TextField(controller:threshold,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Ambang batas (opsional)',border:OutlineInputBorder())),
    const SizedBox(height:20),FilledButton(onPressed:busy?null:save,child:const Text('Simpan'))
  ]));
}
