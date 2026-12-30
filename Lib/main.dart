import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
void main()=>runApp(const MaterialApp(home:Home()));
class Home extends StatefulWidget {const Home({super.key}); @override State<Home> createState()=>StateHome();}
class StateHome extends State<Home>{
List<dynamic> db=[]; double weight=0; int boxes=0; String status='Photographier le bon';
@override void initState(){super.initState();rootBundle.loadString('assets/products.json').then((v){db=jsonDecode(v);});}
Future<void> scan(ImageSource source) async {
final f=await ImagePicker().pickImage(source:source);if(f==null)return;
final reader=TextRecognizer(); double total=0;int count=0;List<String> errors=[];
try{final result=await reader.processImage(InputImage.fromFilePath(f.path));
for(final b in result.blocks){for(final l in b.lines){
final t=l.text.toUpperCase();
final m=RegExp(r'\bMN[A-Z0-9]{4,8}\b').firstMatch(t);if(m==null)continue;
final code=m.group(0)!;final p=db.where((x)=>x['code']==code).firstOrNull;
if(p==null){errors.add(code);continue;}
final tail=t.substring(m.end);if(RegExp(r'^\s*R\b').hasMatch(tail))continue;
final nums=RegExp(r'\b\d+\b').allMatches(tail).map((m)=>int.parse(m.group(0)!)).where((n)=>n>0).toList();
if(nums.isEmpty){errors.add('$code quantité');continue;}
final q=nums.last;final n=p['pack'] as int;final full=q~/n;
count+=full;total+=full*(p['carton'] as num)+(q%n)*(p['unit'] as num);
}}
setState((){weight=total;boxes=count;status=errors.isEmpty?'Vérifier le résultat':'Données à vérifier : ${errors.join(', ')}';});
}catch(e){setState(()=>status='Lecture impossible : $e');}finally{await reader.close();}
}
@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('NOVOVET')),body:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
FilledButton(onPressed:()=>scan(ImageSource.camera),child:const Text('📷 Photographier le bon')),
OutlinedButton(onPressed:()=>scan(ImageSource.gallery),child:const Text('Choisir une photo')),
Text(status),Text('${weight.toStringAsFixed(2)} kg',style:const TextStyle(fontSize:36)),Text('$boxes cartons complets + reste')])));}
