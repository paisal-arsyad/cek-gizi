import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:bmi/default/first.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bmi/default/setting.dart';
import 'package:http/http.dart' as http;

import 'helper/fontscale.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _bantuan();
  }

  // BLOG

  Future<void> _bantuan() async {
    try {
      const url =
          "http://www.cek-gizi.blogspot.com/feeds/posts/summary/-/artikel?alt=json&max-results=7";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        print('konek');
        //HTTP OK is 200
        final Map items = json.decode(response.body);
        String bantuanDB = json.encode(
          items,
        ); // ubah MAP ke string supaya bisa disimpan ke dalam SharedPref
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('BANTUANDB', bantuanDB); // simpan ke SharedPref
      }
    } on Exception catch (e) {
      print("Failed to Invoke: '$e'.");
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // print("$banner - $inters");
    return MaterialApp(
      //BAHASA
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate, // Here !
      ],
      supportedLocales: const [Locale('id', '')],
      title: judulAplikasi,
      // hamil
      theme: ThemeData(
        // Define the default Brightness and Colors
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: Colors.blue[800],
          secondary: Colors.blue[200],
        ),
        useMaterial3: false,
      ),

      debugShowCheckedModeBanner: false, // Menghilangkan tulisan "debug"

      builder:
          (context, child) =>
              isLoading
                  ? Container(
                    color: Colors.white,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            mottoAplikasi,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 20),
                              decoration: TextDecoration.none,
                              color: Colors.blue,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "... loading ...",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 16),
                              decoration: TextDecoration.none,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  : BaseWidget(child: child!),
      initialRoute: '/',
      routes: {'/': (context) => FIRST()},
    );
  }
}

class BaseWidget extends StatelessWidget {
  final Widget child;
  const BaseWidget({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: child);
  }
}
