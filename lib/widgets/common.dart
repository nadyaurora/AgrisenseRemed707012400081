import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

void message(BuildContext context,String text,{bool error=false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content:Text(text),backgroundColor:error?Colors.red.shade700:Colors.green.shade700));
}
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override Widget build(BuildContext context) {
    final app=context.watch<AppProvider>();
    if(app.online) return const SizedBox.shrink();
    return Container(width:double.infinity,padding:const EdgeInsets.all(10),
      color:Colors.orange.shade800,child:const Text('Mode Offline – menampilkan data tersimpan',
        style:TextStyle(color:Colors.white,fontWeight:FontWeight.w600)));
  }
}
