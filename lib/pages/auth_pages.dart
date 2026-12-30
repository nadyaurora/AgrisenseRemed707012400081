import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState()=>_LoginPageState(); }
class _LoginPageState extends State<LoginPage> {
  final email=TextEditingController(),password=TextEditingController(); bool busy=false;
  Future<void> submit() async {
    setState(()=>busy=true);
    try { await context.read<AppProvider>().login(email.text.trim(),password.text);
      if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomePage()));
    } catch(e) { if(mounted) message(context,e.toString(),error:true); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  @override Widget build(BuildContext context)=>Scaffold(body:Center(child:SingleChildScrollView(
    padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),
      child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        const Icon(Icons.agriculture,size:68,color:Color(0xFF477A3D)),
        const SizedBox(height:12),Text('AgriSense',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),
        const Text('Monitoring Sensor Pertanian Kabupaten Bandung'),
        const SizedBox(height:32),
        TextField(controller:email,decoration:const InputDecoration(labelText:'Email',prefixIcon:Icon(Icons.email_outlined),border:OutlineInputBorder())),
        const SizedBox(height:12),
        TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Password',prefixIcon:Icon(Icons.lock_outline),border:OutlineInputBorder())),
        const SizedBox(height:20),
        SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:submit,child:busy?const CircularProgressIndicator():const Text('Masuk'))),
        TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RegisterPage())),child:const Text('Belum punya akun? Daftar sebagai petani')),
      ])))));
}
class RegisterPage extends StatefulWidget { const RegisterPage({super.key}); @override State<RegisterPage> createState()=>_RegisterPageState(); }
class _RegisterPageState extends State<RegisterPage> {
  final name=TextEditingController(),email=TextEditingController(),pass=TextEditingController(),confirm=TextEditingController(); bool busy=false;
  Future<void> submit() async {
    if(name.text.trim().isEmpty||email.text.trim().isEmpty||pass.text.isEmpty||pass.text!=confirm.text){message(context,'Lengkapi data dan pastikan konfirmasi password sama.',error:true);return;}
    setState(()=>busy=true);
    try { await context.read<AppProvider>().register(name.text.trim(),email.text.trim(),pass.text,confirm.text);
      if(mounted){message(context,'Registrasi berhasil. Silakan login.');Navigator.pop(context);}
    } catch(e){if(mounted)message(context,e.toString(),error:true);}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Registrasi Petani')),body:ListView(padding:const EdgeInsets.all(20),children:[
    for(final item in [('Nama',name,false),('Email',email,false),('Password',pass,true),('Konfirmasi Password',confirm,true)])
      Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:item.$2,obscureText:item.$3,decoration:InputDecoration(labelText:item.$1,border:const OutlineInputBorder()))),
    FilledButton(onPressed:busy?null:submit,child:const Text('Daftar'))
  ]));
}
