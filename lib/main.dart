import 'package: flutter/material.dart';

 import 'package: supabase_flutter/supabase_flutter.dart';

 import 'screens.dart';



 Future<void> main() async {

 Widgets FlutterBinding.ensureInitialized();

 const url= String.fromEnvironment('SUPABASE_URL');

const key String.fromEnvironment('SUPABASE_ANON_KEY"); 

if (url.isEmpty || key.isEmpty) {  v

 runApp(const SetupApp());

 return;

 }

 await Supabase.initialize(url: url, anonkey: key);

 runApp(const PdfMarketApp());

 }



 class SetupApp extends StatelessWidget {

 const SetupApp({super.key});

 @override

Widget build(BuildContext context) => MaterialApp(  v

debug ShowCheckedModeBanner: false, 

theme: ThemeData(color SchemeSeed: Colors.indigo, useMaterial3: true), 

home: const Scaffold(  v

body: Center(child: Padding(  v

 padding: EdgeInsets.all(24),

 child: Text('PDF Market setup required. Run with-dart-define-SUPABASE_URL=..

 )),

 ),



 }



 class PdfMarketApp extends Statelesswidget {

 const PdfMarketApp({super.key});

 @override

 v Widget build(BuildContext context) => MaterialApp(

 title: 'PDF Market',

 debugShowCheckedModeBanner: false,

 theme: ThemeData(color SchemeSeed: Colors.indigo, useMaterial3: true),

 home: const AuthGate(),

 );

 }



 class AuthGate extends StatelessWidget {

const AuthGate({super.key}); 

@override 

Widget build(BuildContext context) => StreamBuilder(  v

stream: Supabase.instance.client.auth.onAuthStateChange, 

builder: (context, snapshot) {  v

final user Supabase.instance.client.auth.currentUser; 

 return user == null? const LoginScreen() const HomeScreen();

 },

 );

 }
